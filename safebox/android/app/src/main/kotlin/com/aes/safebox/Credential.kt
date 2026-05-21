package com.aes.safebox

data class Credential(
    val id: String,
    val username: String?,
    val password: String?,
    val url: String?,
    val description: String?
) {
    companion object {
        @Suppress("UNCHECKED_CAST")
        fun fromMap(map: Map<String, Any>): Credential {
            return Credential(
                id = map["id"] as? String ?: "",
                username = map["username"] as? String,
                password = map["password"] as? String,
                url = map["url"] as? String,
                description = map["description"] as? String
            )
        }
    }
}