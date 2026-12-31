local s,id=GetID()
Duel.LoadScript("requipped.lua")
local R=Requipped
s.listed_series={R.SET}
function s.initial_effect(c)
 c:EnableReviveLimit();Link.AddProcedure(c,R.mon,2,2)
 R.commander(c,SUMMON_TYPE_LINK);R.swap(c,false)
 local tg,op=R.summon(LOCATION_GRAVE,nil,POS_FACEUP,false,function(e,tp) return c:GetLinkedZone(tp) end)
 R.effect(c,EFFECT_TYPE_IGNITION,nil,LOCATION_MZONE,1,true,tg,op,nil,nil,CATEGORY_SPECIAL_SUMMON)
end
