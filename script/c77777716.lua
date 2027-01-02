local s,id=GetID()
Duel.LoadScript("witchcrafter_legacy.lua")
local W=WitchLegacy
s.listed_series={W.SET,W.RUM,W.RDM}
function s.initial_effect(c)
 W.xyzbase(c,4,2,aux.FilterBoolFunctionEx(Card.IsRace,RACE_SPELLCASTER),5);W.selfsp(c,id,true);W.place(c)
 W.pop(c,"destroy",true,LOCATION_MZONE,false,nil,nil,Cost.DetachFromSelf(2),{id,1},LOCATION_MZONE,function(e,tp) W.add(tp,W.mon,LOCATION_DECK) end)
 local function mat(n) return function(e) return c:GetOverlayCount()>=n end end
 W.single(c,EFFECT_UPDATE_ATTACK,function() return c:GetOverlayCount()*200 end,mat(3));W.single(c,EFFECT_UPDATE_DEFENSE,function() return c:GetOverlayCount()*200 end,mat(3))
 W.single(c,EFFECT_INDESTRUCTABLE_EFFECT,1,mat(4));W.single(c,EFFECT_CANNOT_BE_EFFECT_TARGET,1,mat(4));W.single(c,EFFECT_DIRECT_ATTACK,1,mat(5))
 W.effect(c,EFFECT_TYPE_SINGLE|EFFECT_TYPE_CONTINUOUS,EVENT_ATTACK_ANNOUNCE,nil,nil,nil,nil,function(e,tp) c:RemoveOverlayCard(tp,1,1,REASON_EFFECT) end,function(e) return c:GetOverlayCount()>=5 and Duel.GetAttackTarget()==nil end)
end
