/* Shared declarations for the SoR4Bots proxy modules. */
#pragma once
#include <stdint.h>
enum { LV_ERROR = 0, LV_INFO = 1, LV_DEBUG = 2 };
void logf_(int lv, const char *fmt, ...) __attribute__((format(printf, 2, 3)));
#define LOGE(...) logf_(LV_ERROR, __VA_ARGS__)
#define LOGI(...) logf_(LV_INFO, __VA_ARGS__)
#define LOGD(...) logf_(LV_DEBUG, __VA_ARGS__)

enum { BTN_A, BTN_B, BTN_X, BTN_Y, BTN_BACK, BTN_GUIDE, BTN_START, BTN_LSTICK, BTN_RSTICK,
       BTN_LB, BTN_RB, BTN_UP, BTN_DOWN, BTN_LEFT, BTN_RIGHT, BTN_COUNT };
enum { AX_LX, AX_LY, AX_RX, AX_RY, AX_LT, AX_RT, AX_COUNT };

typedef struct {
    /* [General] */
    int logLevel, inputFallbackSeconds, diagnostics;
    /* [Bots] */
    int botOn[3], botColor[3]; char botChar[3][32];      /* m3: P2..P4 bot choices from the F7 menu (saved to the ini) */
    int botNormalized;                                   /* m7: bits of bots forced OFF at load (P3 on without P2, ...) */
    int overlay;                                          /* [Debug] Overlay=0 turns the drawn menu off (tests) */
    int startActive, attachDelayMs, attachOnF7, reorderLatePads, settleMs;
    /* [Input] */
    int legacyDrivers, hideDuplicatePads;
    int menuCombo;                       /* v1.4: [Input] MenuCombo: 0 = Off, 1 = Back+Start (default), 2 = L3+R3 */
    /* [Brain] */
    int fallbackTest, retreatMaxMs, menuConfirmMs, menuConfirmMaxTaps, focusGraceMs, resumeGraceMs;
    int smart, attackButton, jumpButton, specialButton, useSpecials, specialMinLifePct, retreatLifePct;
    float attackRange, laneTolerance, followDistance;     /* 0 = automatic */
    int comboHits, comboTapMs, comboPauseMs;
    /* m4 */
    int botAggr[3];                                       /* [Bots] PnAggression: 0 Low, 1 Normal, 2 High */
    int botAlt[3][5];                                     /* v1.4b: [Bots] PnAltBlitz/Neutral/Forward/Air/Star: 0 Keep, 1 Default, 2 Alt */
    int botOpener[3];                                     /* v1.4b: [Bots] PnOpener: 0 Jab (as before), 1 Blitz (Normal only) */
    int defSpecialMinLifePct, starButton, starMode;       /* starMode 0 = auto (game's control option), 1 = StarButton, 2 = Y+B */
    int backAttack;                                       /* 0 off, 1 RT, 2 back+X */
    int useStars, usePickups, useGrabs, foodLifePct;
    int itemHeadStartMs, breakObjects;   /* m5: PlayerItemHeadStartSec (v1.3: money and stars, default 7), BreakObjects */
    int weaponHeadStartMs;               /* v1.3: WeaponHeadStartSec (weapons keep the old 10 s default) */
    int jumpAttacks;                     /* m6: JumpAttacks (jump-ins, air hits, jump-cancel combos, air special) */
    int friendlyRetaliate;               /* m7.4: FriendlyRetaliate (friendly fire on: a bot hits a human back once per hit taken) */
    int weaponThrows;                    /* m7.2: WeaponThrows (throw held melee weapons at range / before they break) */
    int perkWaitSec, starSavePct;        /* v1.2: [Brain] PerkWaitSeconds (Survival perks, Normal), StarSaveHealth (Survival star saving, Normal) */
    int fullHealLifePct;                 /* v1.4: [Brain] FullHealLifePercent (default 60; 0 = off; Normal skips full heals above this) */
    int bloodthirstSkipFood;             /* v1.4: [Brain] BloodthirstSkipFood (default 1; bot with Bloodthirst skips food and reserve) */
    int starSaveOnly;                    /* v1.4: [Brain] StarSaveOnly (default 0; 1 = apply star saving in all modes and skills) */
    int botsAdvanceWhenPlayersDown;      /* v1.4: [Brain] BotsAdvanceWhenPlayersDown (default 1; walk forward when all humans are down) */
    int botSkill;                        /* v1.1 (m8): [Brain] BotSkill 0 = Easy (the v1.0 bots, unchanged), 1 = Normal (sor4mania.inc; called Mania internally) */
    /* [TestBrain] (also the fallback when the game state can't be read) */
    int joinButton, joinPresses, testAttackButton, attackIntervalMs, walkMs, jumpEvery;
    /* [Debug] */
    int dumpState, dumpEveryNFrames, brainLogMs, p1WatchMs;   /* m6: P1 watch line every N ms (0 = off) */
    /* [Display] v1.1 stage 3 */
    int forceBorderless;                 /* ForceBorderless=1: the game's exclusive fullscreen request becomes borderless (desktop) fullscreen, so the F7 overlay can show */
    int overlayMode;                     /* v1.4: [Display] OverlayMode: 0 = Auto (layered on Windows, plain under Wine/fallback), 1 = Layered, 2 = Plain */
} Config;
extern Config C;
