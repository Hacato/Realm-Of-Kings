local s,id=GetID()
Duel.LoadScript("witchcrafter_legacy.lua")
local W=WitchLegacy
s.listed_series={W.SET,W.RUM,W.RDM}
function s.initial_effect(c)
 W.xyzbase(c,6,2);W.place(c)
 W.effect(c,EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS,EVENT_PHASE|PHASE_STANDBY,LOCATION_PZONE,nil,true,nil,function(e,tp) for tc in Duel.GetMatchingGroup(Card.IsFaceup,tp,LOCATION_MZONE,0,nil):Iter() do W.single(tc,EFFECT_UPDATE_ATTACK,100,nil,W.RESET) end end,function(e,tp) return Duel.GetTurnPlayer()==tp end)
 W.single(c,EFFECT_UPDATE_ATTACK,function() return c:GetOverlayCount()*100 end);W.single(c,EFFECT_PIERCE,1)
 W.effect(c,EFFECT_TYPE_IGNITION,nil,LOCATION_MZONE,nil,true,function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.IsPlayerCanDraw(tp,1) end end,function(e,tp) Duel.Draw(tp,1,REASON_EFFECT) end,nil,Cost.DetachFromSelf(1),CATEGORY_DRAW)
end
