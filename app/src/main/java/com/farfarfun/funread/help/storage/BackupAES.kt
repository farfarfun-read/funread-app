package com.farfarfun.funread.help.storage

import cn.hutool.crypto.symmetric.AES
import com.farfarfun.funread.help.config.LocalConfig
import com.farfarfun.funread.utils.MD5Utils

class BackupAES : AES(
    MD5Utils.md5Encode(LocalConfig.password ?: "").encodeToByteArray(0, 16)
)