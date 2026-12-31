local s,id=GetID()
Duel.LoadScript("abyssal_dread.lua")
local A=AbyssalDread
s.listed_series={A.SET}
function s.initial_effect(c)
 A.effect(c,EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O,EVENT_TO_GRAVE,nil,0,id,A.sptg(LOCATION_GRAVE,A.RACE),function(e,tp) if A.sp(e,tp,LOCATION_GRAVE,A.RACE) then A.lock(e,tp) end end,function(e,tp,eg,ep,ev,re) return c:IsReason(REASON_EFFECT) and re and re:IsMonsterEffect() and A.sea(re:GetHandler()) end,nil,CATEGORY_SPECIAL_SUMMON,EFFECT_FLAG_DELAY)
 A.effect(c,EFFECT_TYPE_IGNITION,nil,LOCATION_GRAVE,1,{id,1},A.sptg(LOCATION_DECK,RACE_FISH),function(e,tp) A.sp(e,tp,LOCATION_DECK,RACE_FISH) end,nil,Cost.SelfBanish,CATEGORY_SPECIAL_SUMMON)
end
