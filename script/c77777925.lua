local s,id=GetID()
Duel.LoadScript("witchcrafter_legacy.lua")
local W=WitchLegacy
s.listed_series={W.SET,W.RUM,W.RDM}
function s.initial_effect(c)
 c:EnableReviveLimit();Link.AddProcedure(c,function(tc) return W.mon(tc) and not tc:IsType(TYPE_LINK) end,1,1)
 local tg,op=W.summon(LOCATION_EXTRA,false,function(e,tp) return c:GetLinkedZone(tp) end);W.effect(c,EFFECT_TYPE_IGNITION,nil,LOCATION_MZONE,nil,true,tg,op,nil,nil,CATEGORY_SPECIAL_SUMMON)
end
