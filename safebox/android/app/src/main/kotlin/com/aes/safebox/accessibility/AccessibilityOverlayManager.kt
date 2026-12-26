package com.aes.safebox.accessibility

import android.accessibilityservice.AccessibilityService
import android.app.UiModeManager
import android.content.Context
import android.graphics.Color
import android.graphics.PixelFormat
import android.graphics.drawable.GradientDrawable
import android.text.Editable
import android.text.InputType
import android.text.TextWatcher
import android.util.AttributeSet
import android.view.Gravity
import android.view.KeyEvent
import android.view.MotionEvent
import android.view.View
import android.view.ViewConfiguration
import android.view.ViewGroup
import android.view.WindowInsets
import android.view.WindowManager
import android.view.inputmethod.EditorInfo
import android.widget.AbsListView
import android.widget.AdapterView
import android.widget.BaseAdapter
import android.widget.Button
import android.widget.EditText
import android.widget.FrameLayout
import android.widget.ImageButton
import android.widget.LinearLayout
import android.widget.ListView
import android.widget.ProgressBar
import android.widget.TextView
import com.aes.safebox.R
import com.aes.safebox.autofill.PasswordEntry
import kotlin.math.abs

/**
 * Плавающая иконка + панель выбора записи поверх чужих окон.
 * Иконка: TYPE_ACCESSIBILITY_OVERLAY + FLAG_NOT_FOCUSABLE (ввод не перехватывает).
 * Панель: focusable-оверлей, Back/тап мимо — закрытие, тема по UiModeManager.
 *
 * Клавиатура: SOFT_INPUT_ADJUST_NOTHING + WindowInsets.ime() — карточка
 * поднимается над IME вручную (замена deprecated SOFT_INPUT_ADJUST_RESIZE).
 */
class AccessibilityOverlayManager(
  private val service: AccessibilityService,
  private val onIconTapped: () -> Unit,
  private val onEntrySelected: (PasswordEntry) -> Unit,
  private val onOpenApp: () -> Unit,
  private val onPanelClosed: () -> Unit,
) {

  sealed class PanelState {
    object Loading : PanelState()
    object Locked : PanelState()
    class Entries(val entries: List<PasswordEntry>) : PanelState()
  }

  private val wm = service.getSystemService(Context.WINDOW_SERVICE) as WindowManager

  private var iconView: DraggableIconView? = null
  private var panelRoot: FrameLayout? = null
  private var panelContent: LinearLayout? = null

  private var imeVisible = false
  private var refreshListLayout: (() -> Unit)? = null

  val isPanelShowing: Boolean get() = panelRoot != null
  val isShowing: Boolean get() = panelRoot != null || iconView != null

  // --- Иконка ---

  /**
   * Перетаскиваемая иконка. Жест обрабатывается внутри View:
   * onTouchEvent + performClick (клик доступен и сервисам доступности).
   * OnTouchListener не используется намеренно.
   */
  private inner class DraggableIconView @JvmOverloads constructor(
    context: Context,
    attrs: AttributeSet? = null,
  ) : androidx.appcompat.widget.AppCompatImageView(context, attrs) {

    private val touchSlop = ViewConfiguration.get(context).scaledTouchSlop

    private var windowParams: WindowManager.LayoutParams? = null
    private var iconSize = 0

    private var startX = 0
    private var startY = 0
    private var downX = 0f
    private var downY = 0f
    private var dragged = false

    fun bind(params: WindowManager.LayoutParams, size: Int) {
      windowParams = params
      iconSize = size
    }

    override fun performClick(): Boolean {
      super.performClick()
      onIconTapped()
      return true
    }

    override fun onTouchEvent(event: MotionEvent): Boolean {
      val params = windowParams ?: return super.onTouchEvent(event)
      when (event.actionMasked) {
        MotionEvent.ACTION_DOWN -> {
          startX = params.x
          startY = params.y
          downX = event.rawX
          downY = event.rawY
          dragged = false
          isPressed = true
          return true
        }

        MotionEvent.ACTION_MOVE -> {
          val dx = event.rawX - downX
          val dy = event.rawY - downY
          if (!dragged && (abs(dx) > touchSlop || abs(dy) > touchSlop)) {
            dragged = true
          }
          if (dragged) {
            val metrics = resources.displayMetrics
            params.x = (startX + dx).toInt()
              .coerceIn(0, metrics.widthPixels - iconSize)
            params.y = (startY + dy).toInt()
              .coerceIn(0, metrics.heightPixels - iconSize)
            runCatching { wm.updateViewLayout(this, params) }
          }
          return true
        }

        MotionEvent.ACTION_UP -> {
          isPressed = false
          if (dragged) {
            val metrics = resources.displayMetrics
            val left = params.x + iconSize / 2 < metrics.widthPixels / 2
            params.x = if (left) 0 else metrics.widthPixels - iconSize
            runCatching { wm.updateViewLayout(this, params) }
            AccessibilityPrefs.saveIconPosition(service, params.y, left)
          } else {
            performClick()
          }
          return true
        }

        MotionEvent.ACTION_CANCEL -> {
          isPressed = false
          dragged = false
          return true
        }
      }
      return super.onTouchEvent(event)
    }
  }

  fun showIcon() {
    if (iconView != null || !AccessibilityPrefs.isEnabled(service)) return
    val palette = palette()
    val size = dp(48)
    val metrics = service.resources.displayMetrics
    val savedY = AccessibilityPrefs.iconY(service)
    val params = WindowManager.LayoutParams(
      size,
      size,
      WindowManager.LayoutParams.TYPE_ACCESSIBILITY_OVERLAY,
      WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE,
      PixelFormat.TRANSLUCENT,
    ).apply {
      gravity = Gravity.TOP or Gravity.START
      x = if (AccessibilityPrefs.iconLeft(service)) 0 else metrics.widthPixels - size
      y = if (savedY >= 0) {
        savedY.coerceIn(0, metrics.heightPixels - size)
      } else {
        (metrics.heightPixels * 0.35f).toInt()
      }
    }
    val icon = DraggableIconView(service).apply {
      setImageResource(R.drawable.vpn_key_24px)
      setColorFilter(palette.onAccent)
      background = GradientDrawable().apply {
        shape = GradientDrawable.OVAL
        setColor(palette.accent)
      }
      val padding = dp(12)
      setPadding(padding, padding, padding, padding)
      contentDescription = service.getString(R.string.accessibility_icon_description)
      elevation = dp(6).toFloat()
      isClickable = true
      bind(params, size)
    }
    try {
      wm.addView(icon, params)
      iconView = icon
    } catch (_: Exception) {
    }
  }

  fun hideIcon() {
    val view = iconView ?: return
    iconView = null
    try {
      wm.removeViewImmediate(view)
    } catch (_: Exception) {
    }
  }

  // --- Панель ---

  fun showPanel(state: PanelState) {
    val content = ensureShell() ?: return
    content.removeAllViews()
    refreshListLayout = null
    when (state) {
      PanelState.Loading -> renderLoading(content)
      PanelState.Locked -> renderLocked(content)
      is PanelState.Entries -> renderEntries(content, state.entries)
    }
  }

  fun hidePanel() = dismissPanel(notify = false)

  fun hideAll() {
    dismissPanel(notify = false)
    hideIcon()
  }

  private fun dismissPanel(notify: Boolean) {
    val root = panelRoot ?: return
    panelRoot = null
    panelContent = null
    refreshListLayout = null
    imeVisible = false
    try {
      wm.removeViewImmediate(root)
    } catch (_: Exception) {
    }
    if (notify) onPanelClosed()
  }

  private inner class PanelRoot @JvmOverloads constructor(
    context: Context,
    attrs: AttributeSet? = null,
  ) : FrameLayout(context, attrs) {
    override fun dispatchKeyEvent(event: KeyEvent): Boolean {
      if (event.keyCode == KeyEvent.KEYCODE_BACK && event.action == KeyEvent.ACTION_UP) {
        dismissPanel(notify = true)
        return true
      }
      return super.dispatchKeyEvent(event)
    }
  }

  private fun ensureShell(): LinearLayout? {
    panelContent?.let { return it }
    val palette = palette()
    val baseBottomMargin = dp(24)

    val root = PanelRoot(service).apply {
      setBackgroundColor(0x66000000)
      isFocusableInTouchMode = true
      setOnClickListener { dismissPanel(notify = true) }
    }

    val card = LinearLayout(service).apply {
      orientation = LinearLayout.VERTICAL
      background = GradientDrawable().apply {
        cornerRadius = dp(20).toFloat()
        setColor(palette.background)
      }
      val padding = dp(16)
      setPadding(padding, padding, padding, padding)
      elevation = dp(8).toFloat()
      setOnClickListener { /* поглощаем тапы внутри карточки */ }
    }

    val header = LinearLayout(service).apply {
      orientation = LinearLayout.HORIZONTAL
      gravity = Gravity.CENTER_VERTICAL
    }
    val title = TextView(service).apply {
      text = service.getString(R.string.app_name)
      textSize = 18f
      setTextColor(palette.textPrimary)
      setTypeface(typeface, android.graphics.Typeface.BOLD)
    }
    header.addView(
      title,
      LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f),
    )
    val close = ImageButton(service).apply {
      setImageResource(android.R.drawable.ic_menu_close_clear_cancel)
      setBackgroundColor(Color.TRANSPARENT)
      setColorFilter(palette.textSecondary)
      contentDescription = service.getString(R.string.accessibility_close)
      setOnClickListener { dismissPanel(notify = true) }
    }
    header.addView(close, LinearLayout.LayoutParams(dp(40), dp(40)))
    card.addView(
      header,
      LinearLayout.LayoutParams(
        ViewGroup.LayoutParams.MATCH_PARENT,
        ViewGroup.LayoutParams.WRAP_CONTENT,
      ),
    )

    val content = LinearLayout(service).apply { orientation = LinearLayout.VERTICAL }
    card.addView(
      content,
      LinearLayout.LayoutParams(
        ViewGroup.LayoutParams.MATCH_PARENT,
        ViewGroup.LayoutParams.WRAP_CONTENT,
      ),
    )

    root.addView(
      card,
      FrameLayout.LayoutParams(
        ViewGroup.LayoutParams.MATCH_PARENT,
        ViewGroup.LayoutParams.WRAP_CONTENT,
        Gravity.BOTTOM,
      ).apply { setMargins(dp(12), dp(12), dp(12), baseBottomMargin) },
    )

    root.setOnApplyWindowInsetsListener { _, insets ->
      val imeBottom = insets.getInsets(WindowInsets.Type.ime()).bottom
      val barsBottom = insets.getInsets(WindowInsets.Type.systemBars()).bottom
      val lp = card.layoutParams as FrameLayout.LayoutParams
      val target = maxOf(imeBottom, barsBottom) + baseBottomMargin
      if (lp.bottomMargin != target) {
        lp.bottomMargin = target
        card.layoutParams = lp
      }
      val visible = insets.isVisible(WindowInsets.Type.ime())
      if (imeVisible != visible) {
        imeVisible = visible
        refreshListLayout?.invoke()
      }
      insets
    }

    val params = WindowManager.LayoutParams(
      ViewGroup.LayoutParams.MATCH_PARENT,
      ViewGroup.LayoutParams.MATCH_PARENT,
      WindowManager.LayoutParams.TYPE_ACCESSIBILITY_OVERLAY,
      WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN,
      PixelFormat.TRANSLUCENT,
    ).apply {
      softInputMode = WindowManager.LayoutParams.SOFT_INPUT_ADJUST_NOTHING
    }

    return try {
      wm.addView(root, params)
      root.requestFocus()
      panelRoot = root
      panelContent = content
      content
    } catch (_: Exception) {
      null
    }
  }

  private fun renderLoading(content: LinearLayout) {
    val palette = palette()
    content.addView(
      ProgressBar(service),
      LinearLayout.LayoutParams(dp(36), dp(36)).apply {
        gravity = Gravity.CENTER_HORIZONTAL
        topMargin = dp(20)
      },
    )
    content.addView(
      TextView(service).apply {
        text = service.getString(R.string.accessibility_loading)
        textSize = 14f
        setTextColor(palette.textSecondary)
        gravity = Gravity.CENTER
      },
      LinearLayout.LayoutParams(
        ViewGroup.LayoutParams.MATCH_PARENT,
        ViewGroup.LayoutParams.WRAP_CONTENT,
      ).apply { topMargin = dp(12); bottomMargin = dp(12) },
    )
  }

  private fun renderLocked(content: LinearLayout) {
    renderMessage(content, service.getString(R.string.accessibility_locked))
    content.addView(
      filledButton(service.getString(R.string.accessibility_open_app)) { onOpenApp() },
      LinearLayout.LayoutParams(
        ViewGroup.LayoutParams.MATCH_PARENT,
        ViewGroup.LayoutParams.WRAP_CONTENT,
      ).apply { topMargin = dp(12) },
    )
  }

  private fun renderEntries(content: LinearLayout, entries: List<PasswordEntry>) {
    if (entries.isEmpty()) {
      renderMessage(content, service.getString(R.string.accessibility_empty))
      content.addView(
        filledButton(service.getString(R.string.accessibility_open_app)) { onOpenApp() },
        LinearLayout.LayoutParams(
          ViewGroup.LayoutParams.MATCH_PARENT,
          ViewGroup.LayoutParams.WRAP_CONTENT,
        ).apply { topMargin = dp(12) },
      )
      return
    }

    val palette = palette()
    val search = EditText(service).apply {
      hint = service.getString(R.string.accessibility_search_hint)
      setHintTextColor(palette.textSecondary)
      setTextColor(palette.textPrimary)
      textSize = 15f
      setSingleLine()
      inputType = InputType.TYPE_CLASS_TEXT
      imeOptions = EditorInfo.IME_ACTION_SEARCH
      background = GradientDrawable().apply {
        cornerRadius = dp(12).toFloat()
        setColor(palette.fieldBackground)
      }
      val padding = dp(12)
      setPadding(padding, padding, padding, padding)
    }
    content.addView(
      search,
      LinearLayout.LayoutParams(
        ViewGroup.LayoutParams.MATCH_PARENT,
        ViewGroup.LayoutParams.WRAP_CONTENT,
      ).apply { topMargin = dp(12) },
    )

    val adapter = EntryAdapter(entries)
    val list = ListView(service).apply {
      divider = null
      this.adapter = adapter
    }
    val listParams = LinearLayout.LayoutParams(
      ViewGroup.LayoutParams.MATCH_PARENT,
      rowHeight() * minOf(entries.size, maxRows()),
    ).apply { topMargin = dp(8) }
    content.addView(list, listParams)

    val emptyText = TextView(service).apply {
      text = service.getString(R.string.accessibility_empty)
      textSize = 14f
      setTextColor(palette.textSecondary)
      gravity = Gravity.CENTER
      visibility = View.GONE
    }
    content.addView(
      emptyText,
      LinearLayout.LayoutParams(
        ViewGroup.LayoutParams.MATCH_PARENT,
        ViewGroup.LayoutParams.WRAP_CONTENT,
      ).apply { topMargin = dp(16) },
    )

    val openButton = filledButton(service.getString(R.string.accessibility_open_app)) {
      onOpenApp()
    }.apply { visibility = View.GONE }
    content.addView(
      openButton,
      LinearLayout.LayoutParams(
        ViewGroup.LayoutParams.MATCH_PARENT,
        ViewGroup.LayoutParams.WRAP_CONTENT,
      ).apply { topMargin = dp(12) },
    )

    fun refresh() {
      val count = adapter.count
      list.visibility = if (count == 0) View.GONE else View.VISIBLE
      emptyText.visibility = if (count == 0) View.VISIBLE else View.GONE
      openButton.visibility = if (count == 0) View.VISIBLE else View.GONE
      listParams.height = rowHeight() * minOf(count, maxRows()).coerceAtLeast(1)
      list.layoutParams = listParams
    }

    refreshListLayout = { refresh() }

    search.addTextChangedListener(object : TextWatcher {
      override fun beforeTextChanged(s: CharSequence?, a: Int, b: Int, c: Int) {}
      override fun onTextChanged(s: CharSequence?, a: Int, b: Int, c: Int) {}
      override fun afterTextChanged(s: Editable?) {
        adapter.filter(s?.toString() ?: "")
        refresh()
      }
    })

    list.onItemClickListener = AdapterView.OnItemClickListener { _, _, position, _ ->
      onEntrySelected(adapter.getItem(position))
    }
  }

  private fun renderMessage(content: LinearLayout, text: String) {
    content.addView(
      TextView(service).apply {
        this.text = text
        textSize = 15f
        setTextColor(palette().textSecondary)
        gravity = Gravity.CENTER
      },
      LinearLayout.LayoutParams(
        ViewGroup.LayoutParams.MATCH_PARENT,
        ViewGroup.LayoutParams.WRAP_CONTENT,
      ).apply { topMargin = dp(20); bottomMargin = dp(4) },
    )
  }

  private fun filledButton(text: String, onClick: () -> Unit): Button {
    val palette = palette()
    return Button(service).apply {
      this.text = text
      isAllCaps = false
      setTextColor(palette.onAccent)
      background = GradientDrawable().apply {
        cornerRadius = dp(14).toFloat()
        setColor(palette.accent)
      }
      setOnClickListener { onClick() }
    }
  }

  private inner class EntryAdapter(
    private val all: List<PasswordEntry>,
  ) : BaseAdapter() {

    private var shown: List<PasswordEntry> = all

    fun filter(query: String) {
      val q = query.trim().lowercase()
      shown = if (q.isEmpty()) {
        all
      } else {
        all.filter {
          it.title.lowercase().contains(q) ||
            it.login.lowercase().contains(q) ||
            it.url.lowercase().contains(q)
        }
      }
      notifyDataSetChanged()
    }

    override fun getCount(): Int = shown.size
    override fun getItem(position: Int): PasswordEntry = shown[position]
    override fun getItemId(position: Int): Long = position.toLong()

    override fun getView(position: Int, convertView: View?, parent: ViewGroup): View {
      val palette = palette()
      val row = convertView as? LinearLayout ?: LinearLayout(service).apply {
        orientation = LinearLayout.VERTICAL
        gravity = Gravity.CENTER_VERTICAL
        layoutParams = AbsListView.LayoutParams(
          ViewGroup.LayoutParams.MATCH_PARENT,
          rowHeight(),
        )
        val padding = dp(8)
        setPadding(padding, 0, padding, 0)
        addView(
          TextView(service).apply {
            textSize = 16f
            setSingleLine()
            ellipsize = android.text.TextUtils.TruncateAt.END
          },
          LinearLayout.LayoutParams(
            ViewGroup.LayoutParams.MATCH_PARENT,
            ViewGroup.LayoutParams.WRAP_CONTENT,
          ),
        )
        addView(
          TextView(service).apply {
            textSize = 13f
            setSingleLine()
            ellipsize = android.text.TextUtils.TruncateAt.END
          },
          LinearLayout.LayoutParams(
            ViewGroup.LayoutParams.MATCH_PARENT,
            ViewGroup.LayoutParams.WRAP_CONTENT,
          ),
        )
      }
      val item = getItem(position)
      val title = row.getChildAt(0) as TextView
      val subtitle = row.getChildAt(1) as TextView
      title.setTextColor(palette.textPrimary)
      subtitle.setTextColor(palette.textSecondary)
      title.text = item.title.ifEmpty { item.login.ifEmpty { item.url } }
      val sub = item.login.ifEmpty { item.url }
      subtitle.text = sub
      subtitle.visibility = if (sub.isEmpty()) View.GONE else View.VISIBLE
      return row
    }
  }

  // --- Тема/метрики ---

  private fun palette(): Palette {
    val uiMode = service.getSystemService(Context.UI_MODE_SERVICE) as UiModeManager
    return Palette(dark = uiMode.nightMode == UiModeManager.MODE_NIGHT_YES)
  }

  private fun maxRows(): Int = if (imeVisible) MAX_ROWS_IME else MAX_VISIBLE_ROWS

  private fun rowHeight(): Int = dp(60)

  private fun dp(value: Int): Int =
    (value * service.resources.displayMetrics.density).toInt()

  private class Palette(dark: Boolean) {
    val background = if (dark) 0xFF1C1B1F.toInt() else 0xFFFFFFFF.toInt()
    val textPrimary = if (dark) 0xFFE6E1E5.toInt() else 0xFF1C1B1F.toInt()
    val textSecondary = if (dark) 0xFFCAC4D0.toInt() else 0xFF49454F.toInt()
    val fieldBackground = if (dark) 0xFF2B2930.toInt() else 0xFFF3EDF7.toInt()
    val accent = 0xFF6750A4.toInt()
    val onAccent = 0xFFFFFFFF.toInt()
  }

  private companion object {
    const val MAX_VISIBLE_ROWS = 5
    const val MAX_ROWS_IME = 3
  }
}
