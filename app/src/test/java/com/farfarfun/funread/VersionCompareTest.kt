package com.farfarfun.funread

import com.farfarfun.funread.help.update.AppReleaseInfo
import com.farfarfun.funread.help.update.AppVariant
import com.farfarfun.funread.help.update.Asset
import com.farfarfun.funread.help.update.GithubRelease
import com.farfarfun.funread.help.update.compareVersionNames
import com.farfarfun.funread.help.update.selectBestReleaseForAbis
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class VersionCompareTest {

    @Test
    fun semverComparison_handlesMultiDigitSegments() {
        assertTrue(compareVersionNames("1.10.0", "1.2.0") > 0)
        assertTrue(compareVersionNames("1.2.0", "1.10.0") < 0)
        assertTrue(compareVersionNames("2.0.0", "1.99.99") > 0)
        assertEquals(0, compareVersionNames("v1.1.0", "1.1.0"))
        assertEquals(0, compareVersionNames("1.1", "1.1.0"))
    }

    @Test
    fun dateVersionComparison_handlesTimestampVersions() {
        assertTrue(compareVersionNames("1.26.112912", "1.26.112910") > 0)
        assertEquals(0, compareVersionNames("1.26.112910", "1.26.112910"))
    }

    @Test
    fun releaseInfo_extractsVersionFromApkName() {
        val info = AppReleaseInfo(
            appVariant = AppVariant.OFFICIAL,
            createdAt = 0L,
            note = "Release notes",
            name = "funread_app_1.1.0.apk",
            downloadUrl = "https://example.com/funread_app_1.1.0.apk",
            assetUrl = "https://api.example.com/asset/1",
            tagName = "v1.1.0"
        )
        assertEquals("1.1.0", info.versionName)
    }

    @Test
    fun releaseInfo_fallsBackToTagNameWhenApkNameHasNoVersionSegment() {
        val info = AppReleaseInfo(
            appVariant = AppVariant.OFFICIAL,
            createdAt = 0L,
            note = "",
            name = "funread.apk",
            downloadUrl = "https://example.com/funread.apk",
            assetUrl = "https://api.example.com/asset/2",
            tagName = "v1.2.3"
        )
        assertEquals("1.2.3", info.versionName)
    }

    @Test
    fun githubRelease_allowsNullBody() {
        val release = GithubRelease(
            assets = listOf(
                Asset(
                    apkUrl = "https://example.com/funread_app_1.1.0.apk",
                    contentType = "application/vnd.android.package-archive",
                    createdAt = "2026-11-29T00:00:00Z",
                    downloadCount = 0,
                    id = 1,
                    name = "funread_app_1.1.0.apk",
                    state = "uploaded",
                    url = "https://api.example.com/asset/1"
                )
            ),
            body = null,
            tagName = "v1.1.0",
            isPreRelease = false
        )
        val parsed = release.gitReleaseToAppReleaseInfo()
        assertEquals(1, parsed.size)
        assertEquals("1.1.0", parsed[0].versionName)
        assertEquals("", parsed[0].note)
        assertEquals(AppVariant.OFFICIAL, parsed[0].appVariant)
    }

    @Test
    fun selectBestReleaseForAbis_prefersDeviceAbiThenUniversal() {
        val v8 = AppReleaseInfo(
            AppVariant.OFFICIAL, 1L, "", "funread_app_1.2.0_arm64-v8a.apk",
            "https://example.com/v8.apk", "u1", "v1.2.0"
        )
        val v7 = AppReleaseInfo(
            AppVariant.OFFICIAL, 1L, "", "funread_app_1.2.0_armeabi-v7a.apk",
            "https://example.com/v7.apk", "u2", "v1.2.0"
        )
        val universal = AppReleaseInfo(
            AppVariant.OFFICIAL, 1L, "", "funread_app_1.2.0_universal.apk",
            "https://example.com/u.apk", "u3", "v1.2.0"
        )
        val all = listOf(universal, v7, v8)

        assertEquals("1.2.0", v8.versionName)
        assertEquals("arm64-v8a", v8.abi)
        assertEquals("armeabi-v7a", v7.abi)
        assertEquals("universal", universal.abi)

        assertEquals(v8, selectBestReleaseForAbis(all, listOf("arm64-v8a", "armeabi-v7a")))
        assertEquals(v7, selectBestReleaseForAbis(all, listOf("armeabi-v7a")))
        assertEquals(universal, selectBestReleaseForAbis(all, listOf("x86_64", "x86")))
    }
}
