local s,id=GetID()
Duel.LoadScript("requipped.lua")
local R=Requipped
s.listed_series={R.SET}
function s.initial_effect(c)
 R.weapon(c)
 R.equipstat(c,EFFECT_UPDATE_ATTACK,500)
 R.equipstat(c,EFFECT_ATTACK_ALL,function(e,tc) return tc:IsSummonType(SUMMON_TYPE_SPECIAL) and 1 or 0 end)
end
