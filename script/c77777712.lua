local s,id=GetID()
Duel.LoadScript("witchcrafter_legacy.lua")
local W=WitchLegacy
s.listed_series={W.SET,W.RUM,W.RDM}
function s.initial_effect(c)
 W.pendulum(c)
 W.pendlevels(c)
 W.mat(c,function(rc) local tg,op=W.summon(LOCATION_GRAVE);W.grant(rc,EFFECT_TYPE_IGNITION,nil,LOCATION_MZONE,id,tg,op,nil,nil,CATEGORY_SPECIAL_SUMMON) end)
end
