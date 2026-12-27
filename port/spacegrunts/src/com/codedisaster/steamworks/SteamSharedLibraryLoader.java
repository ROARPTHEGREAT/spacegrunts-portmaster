package com.codedisaster.steamworks;

/**
 * Stands in for the steamworks4j class of the same name. Steam has no ARM64
 * Linux library, and the original loader lets the resulting UnsatisfiedLinkError
 * escape and end the game. This reports Steam as unavailable, which the game
 * already handles, exactly as on a PC without Steam.
 */
class SteamSharedLibraryLoader {
    static final boolean DEBUG = Boolean.FALSE;

    static void loadLibrary(String name, String path) throws SteamException {
        throw new SteamException("Steam is not available on this device");
    }
}
