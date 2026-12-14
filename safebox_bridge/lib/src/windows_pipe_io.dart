import 'dart:convert';
import 'dart:ffi';
import 'dart:io';
import 'dart:typed_data';

import 'package:ffi/ffi.dart';
import 'package:safebox_bridge/autofill_ipc.dart';

// --- константы Win32 ---
const int _pipeAccessDuplex = 0x00000003;
const int _fileFlagFirstPipeInstance = 0x00080000;
const int _pipeByteWait = 0x00000000; // TYPE_BYTE | READMODE_BYTE | WAIT
const int _pipeUnlimitedInstances = 255;
const int _errorPipeConnected = 535;
const int _errorPipeBusy = 231;
const int _genericRead = 0x80000000;
const int _genericWrite = 0x40000000;
const int _openExisting = 3;
const int _tokenQuery = 0x0008;
const int _tokenUser = 1;
const int _sddlRevision1 = 1;
const int _invalidHandle = -1;

final DynamicLibrary _kernel32 = DynamicLibrary.open('kernel32.dll');
final DynamicLibrary _advapi32 = DynamicLibrary.open('advapi32.dll');

base class _SecurityAttributes extends Struct {
  @Uint32()
  external int nLength;
  external Pointer<Void> lpSecurityDescriptor;
  @Int32()
  external int bInheritHandle;
}

// --- kernel32 ---
final _createNamedPipe = _kernel32
    .lookupFunction<
      IntPtr Function(
        Pointer<Utf16>,
        Uint32,
        Uint32,
        Uint32,
        Uint32,
        Uint32,
        Uint32,
        Pointer<Void>,
      ),
      int Function(Pointer<Utf16>, int, int, int, int, int, int, Pointer<Void>)
    >('CreateNamedPipeW');

final _connectNamedPipe = _kernel32
    .lookupFunction<
      Int32 Function(IntPtr, Pointer<Void>),
      int Function(int, Pointer<Void>)
    >('ConnectNamedPipe');

final _readFile = _kernel32
    .lookupFunction<
      Int32 Function(
        IntPtr,
        Pointer<Uint8>,
        Uint32,
        Pointer<Uint32>,
        Pointer<Void>,
      ),
      int Function(int, Pointer<Uint8>, int, Pointer<Uint32>, Pointer<Void>)
    >('ReadFile');

final _writeFile = _kernel32
    .lookupFunction<
      Int32 Function(
        IntPtr,
        Pointer<Uint8>,
        Uint32,
        Pointer<Uint32>,
        Pointer<Void>,
      ),
      int Function(int, Pointer<Uint8>, int, Pointer<Uint32>, Pointer<Void>)
    >('WriteFile');

final _flushFileBuffers = _kernel32
    .lookupFunction<Int32 Function(IntPtr), int Function(int)>(
      'FlushFileBuffers',
    );

final _disconnectNamedPipe = _kernel32
    .lookupFunction<Int32 Function(IntPtr), int Function(int)>(
      'DisconnectNamedPipe',
    );

final _closeHandle = _kernel32
    .lookupFunction<Int32 Function(IntPtr), int Function(int)>('CloseHandle');

final _createFile = _kernel32
    .lookupFunction<
      IntPtr Function(
        Pointer<Utf16>,
        Uint32,
        Uint32,
        Pointer<Void>,
        Uint32,
        Uint32,
        IntPtr,
      ),
      int Function(Pointer<Utf16>, int, int, Pointer<Void>, int, int, int)
    >('CreateFileW');

final _getCurrentProcess = _kernel32
    .lookupFunction<IntPtr Function(), int Function()>('GetCurrentProcess');

final _getLastError = _kernel32
    .lookupFunction<Uint32 Function(), int Function()>('GetLastError');

final _localFree = _kernel32
    .lookupFunction<IntPtr Function(IntPtr), int Function(int)>('LocalFree');

// --- advapi32 ---
final _openProcessToken = _advapi32
    .lookupFunction<
      Int32 Function(IntPtr, Uint32, Pointer<IntPtr>),
      int Function(int, int, Pointer<IntPtr>)
    >('OpenProcessToken');

final _getTokenInformation = _advapi32
    .lookupFunction<
      Int32 Function(IntPtr, Int32, Pointer<Void>, Uint32, Pointer<Uint32>),
      int Function(int, int, Pointer<Void>, int, Pointer<Uint32>)
    >('GetTokenInformation');

final _convertSidToStringSid = _advapi32
    .lookupFunction<
      Int32 Function(Pointer<Void>, Pointer<Pointer<Utf16>>),
      int Function(Pointer<Void>, Pointer<Pointer<Utf16>>)
    >('ConvertSidToStringSidW');

final _convertStringSD = _advapi32
    .lookupFunction<
      Int32 Function(
        Pointer<Utf16>,
        Uint32,
        Pointer<Pointer<Void>>,
        Pointer<Uint32>,
      ),
      int Function(Pointer<Utf16>, int, Pointer<Pointer<Void>>, Pointer<Uint32>)
    >('ConvertStringSecurityDescriptorToSecurityDescriptorW');

// --- low-level I/O ---
bool _readExact(int h, Pointer<Uint8> buf, int n) {
  var off = 0;
  final got = calloc<Uint32>();
  while (off < n) {
    final ok = _readFile(h, buf.elementAt(off), n - off, got, nullptr);
    final read = got.value;
    if (ok == 0 || read == 0) {
      calloc.free(got);
      return false;
    }
    off += read;
  }
  calloc.free(got);
  return true;
}

bool _writeAll(int h, Pointer<Uint8> buf, int n) {
  var off = 0;
  final wr = calloc<Uint32>();
  while (off < n) {
    final ok = _writeFile(h, buf.elementAt(off), n - off, wr, nullptr);
    if (ok == 0) {
      calloc.free(wr);
      return false;
    }
    off += wr.value;
  }
  calloc.free(wr);
  return true;
}

Map<String, dynamic>? readPipeFrame(int h) {
  final header = calloc<Uint8>(4);
  if (!_readExact(h, header, 4)) {
    calloc.free(header);
    return null;
  }
  final len = ByteData.sublistView(header.asTypedList(4))
      .getUint32(0, Endian.host);
  calloc.free(header);
  if (len == 0 || len > kMaxAutofillMessageBytes) return null;
  final body = calloc<Uint8>(len);
  if (!_readExact(h, body, len)) {
    calloc.free(body);
    return null;
  }
  final bytes = Uint8List.fromList(body.asTypedList(len));
  calloc.free(body);
  try {
    final d = jsonDecode(utf8.decode(bytes));
    return d is Map<String, dynamic> ? d : null;
  } catch (_) {
    return null;
  }
}

bool writePipeFrame(int h, Map<String, dynamic> msg) {
  final data = encodeFrame(msg);
  final buf = calloc<Uint8>(data.length);
  buf.asTypedList(data.length).setAll(0, data);
  final ok = _writeAll(h, buf, data.length);
  calloc.free(buf);
  return ok;
}

// --- security descriptor: deny NETWORK, allow только текущий пользователь ---
String? _currentUserSid() {
  final hToken = calloc<IntPtr>();
  if (_openProcessToken(_getCurrentProcess(), _tokenQuery, hToken) == 0) {
    calloc.free(hToken);
    return null;
  }
  final token = hToken.value;
  calloc.free(hToken);
  final retLen = calloc<Uint32>();
  _getTokenInformation(token, _tokenUser, nullptr, 0, retLen);
  final len = retLen.value;
  String? result;
  if (len > 0) {
    final buf = calloc<Uint8>(len);
    if (_getTokenInformation(token, _tokenUser, buf.cast(), len, retLen) != 0) {
      // TOKEN_USER.User.Sid — первый член структуры (PSID по смещению 0).
      final sid = buf.cast<Pointer<Void>>().value;
      final ppStr = calloc<Pointer<Utf16>>();
      if (_convertSidToStringSid(sid, ppStr) != 0) {
        result = ppStr.value.toDartString();
        _localFree(ppStr.value.address);
      }
      calloc.free(ppStr);
    }
    calloc.free(buf);
  }
  calloc.free(retLen);
  _closeHandle(token);
  return result;
}

Pointer<_SecurityAttributes> _currentUserSA() {
  final sid = _currentUserSid();
  if (sid == null) return nullptr;
  final sddl = 'D:P(D;;GA;;;NU)(A;;GA;;;$sid)'.toNativeUtf16(allocator: calloc);
  final ppSD = calloc<Pointer<Void>>();
  final ok = _convertStringSD(sddl, _sddlRevision1, ppSD, nullptr);
  calloc.free(sddl);
  if (ok == 0) {
    calloc.free(ppSD);
    return nullptr;
  }
  final sa = calloc<_SecurityAttributes>();
  sa.ref.nLength = sizeOf<_SecurityAttributes>();
  sa.ref.lpSecurityDescriptor = ppSD.value;
  sa.ref.bInheritHandle = 0;
  calloc.free(ppSD);
  return sa;
}

void _freeSA(Pointer<_SecurityAttributes> sa) {
  if (sa == nullptr) return;
  final sd = sa.ref.lpSecurityDescriptor;
  if (sd != nullptr) _localFree(sd.address);
  calloc.free(sa);
}

// --- публичный API для сервера/bridge ---
int createServerPipe(String name) {
  final sa = _currentUserSA();
  final namePtr = name.toNativeUtf16(allocator: calloc);
  final h = _createNamedPipe(
    namePtr,
    _pipeAccessDuplex | _fileFlagFirstPipeInstance,
    _pipeByteWait,
    _pipeUnlimitedInstances,
    65536,
    65536,
    0,
    sa.cast(),
  );
  calloc.free(namePtr);
  _freeSA(sa);
  return h;
}

bool connectPipe(int h) {
  final ok = _connectNamedPipe(h, nullptr);
  if (ok != 0) return true;
  return _getLastError() == _errorPipeConnected;
}

void flushPipe(int h) => _flushFileBuffers(h);
void disconnectPipe(int h) => _disconnectNamedPipe(h);
void closePipeHandle(int h) {
  if (h != _invalidHandle) _closeHandle(h);
}

int pipeLastError() => _getLastError();

/// Клиентское подключение. Без WaitNamedPipe: короткий retry при ERROR_PIPE_BUSY.
int openPipeClient(String name, {int timeoutMs = 2000}) {
  final p = name.toNativeUtf16(allocator: calloc);
  final deadline = DateTime.now().add(Duration(milliseconds: timeoutMs));
  var h = _createFile(
    p,
    _genericRead | _genericWrite,
    0,
    nullptr,
    _openExisting,
    0,
    0,
  );
  while (h == _invalidHandle &&
      _getLastError() == _errorPipeBusy &&
      DateTime.now().isBefore(deadline)) {
    sleep(const Duration(milliseconds: 50));
    h = _createFile(
      p,
      _genericRead | _genericWrite,
      0,
      nullptr,
      _openExisting,
      0,
      0,
    );
  }
  calloc.free(p);
  return h;
}
