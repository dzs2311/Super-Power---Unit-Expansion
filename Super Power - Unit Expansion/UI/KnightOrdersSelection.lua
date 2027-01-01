include("IconSupport")
include("SPUE_SelectionManager")

SPUERoutes("PIETY", Controls.PietyUnitLeaderPortrait, {
    {name="Templar", units={"FOOT_KNIGHT_TEMPLAR", "KNIGHT_TEMPLAR"}},
    {name="Hospitaller", units={"FOOT_KNIGHT_HOSPITALLER", "KNIGHT_HOSPITALLER"}},
    {name="Teutonic", units={"FOOT_KNIGHT_TEUTONIC", "KNIGHT_TEUTONIC"},
        civs={CIVILIZATION_GERMANY=true}},
})
