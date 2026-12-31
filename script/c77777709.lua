local s,id=GetID()
Duel.LoadScript("witchcrafter_legacy.lua")
local W=WitchLegacy
s.listed_series={W.SET,W.RUM,W.RDM}
function s.initial_effect(c)
 W.pendulum(c)
 W.pendprotect(c)
 W.single(c,EFFECT_UPDATE_ATTACK,function(e) return Duel.GetMatchingGroupCount(aux.FaceupFilter(W.card),e:GetHandlerPlayer(),LOCATION_ONFIELD,0,nil)*50 end)
 W.pop(c,"destroy",false,LOCATION_ONFIELD,false,nil,function(e) return c:GetAttackedCount()>0 end,nil,true)
end
