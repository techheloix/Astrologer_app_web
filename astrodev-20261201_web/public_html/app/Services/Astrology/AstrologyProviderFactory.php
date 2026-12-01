<?php

namespace App\Services\Astrology;

use Illuminate\Support\Facades\DB;

/**
 * Chooses which astrology data provider the AI Astrologer pipeline uses.
 *
 * Each AI Astrologer can have its own "astrology_provider" (vedic /
 * astrologyapi) set in the admin panel; the "activeAstrologyProvider"
 * systemflag is only the fallback default for astrologers that don't
 * specify one (and for the Master bot, which has no per-astrologer row to
 * read). Existing astrologers default to "vedic", so behavior is unchanged
 * unless an admin explicitly picks a provider per astrologer.
 */
class AstrologyProviderFactory
{
    public static function make(?string $providerName = null): AstrologyProviderInterface
    {
        return self::forName(self::resolveName($providerName));
    }

    /**
     * Returns the *other* provider, only when an admin has explicitly turned
     * on "astrologyFallbackEnabled" — used to fill in data the primary
     * provider couldn't (e.g. an endpoint not covered by its plan), never
     * called unless the primary call already failed.
     */
    public static function fallback(?string $primaryProviderName = null): ?AstrologyProviderInterface
    {
        $enabled = DB::table('systemflag')->where('name', 'astrologyFallbackEnabled')->value('value');
        if ($enabled != '1') {
            return null;
        }

        $fallbackName = self::resolveName($primaryProviderName) === 'astrologyapi' ? 'vedic' : 'astrologyapi';

        return self::forName($fallbackName);
    }

    private static function resolveName(?string $providerName): string
    {
        if (!empty($providerName)) {
            return $providerName;
        }

        return DB::table('systemflag')->where('name', 'activeAstrologyProvider')->value('value') ?: 'vedic';
    }

    private static function forName(string $name): AstrologyProviderInterface
    {
        return $name === 'astrologyapi' ? new AstrologyApiProvider() : new VedicAstrologyProvider();
    }
}
