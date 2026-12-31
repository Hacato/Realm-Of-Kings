local s,id=GetID()
Duel.LoadScript("requipped.lua")
local R=Requipped
s.listed_series={R.SET}
function s.initial_effect(c)
 R.warriorequip(c)
 local tg,op=R.summon(LOCATION_GRAVE,id)
 R.effect(c,EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O,EVENT_TO_GRAVE,nil,1,nil,tg,op,function(e) return c:IsReason(REASON_DESTROY) and c:IsReason(REASON_BATTLE|REASON_EFFECT) end,nil,CATEGORY_SPECIAL_SUMMON,EFFECT_FLAG_DELAY)
end
