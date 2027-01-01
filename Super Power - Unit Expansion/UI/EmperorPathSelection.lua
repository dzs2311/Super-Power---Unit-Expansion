include("IconSupport")
include("SPUE_SelectionManager")

SPUERoutes("PATRONAGE", Controls.PatronageUnitLeaderPortrait, {
    {name="Augustus", units={"GENERAL_BODYGUARD", "SOCII_HASTATI", "VASSAL_BOWMAN"},
        civs={CIVILIZATION_ROME=true, CIVILIZATION_CAESAR=true}},
    {name="Baselius", units={"BUCELLARII_GUARD", "OCEAN_FIRE", "FIRE_THROWER"},
        civs={CIVILIZATION_BYZANTIUM=true}},
    {name="Emperor", units={"TREASURE_FLEET", "CORVETTE", "SHENJI_MUSKETEER"},
        civs={CIVILIZATION_CHINA=true}},
})
