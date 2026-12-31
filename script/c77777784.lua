local s,id=GetID()
Duel.LoadScript("witchcrafter_legacy.lua")
local W=WitchLegacy
s.listed_series={W.SET,W.RUM,W.RDM}
function s.initial_effect(c)
 W.pendulum(c)
 W.pop(c,"destroy",true,LOCATION_ONFIELD,"both",nil,nil,function(e,tp,eg,ep,ev,re,r,rp,chk)
 local f=function(tc) return W.mon(tc) and tc:IsAbleToRemoveAsCost() end;if chk==0 then return Duel.IsExistingMatchingCard(f,tp,LOCATION_GRAVE,0,1,nil) end;Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE);Duel.Remove(Duel.SelectMatchingCard(tp,f,tp,LOCATION_GRAVE,0,1,1,nil),POS_FACEUP,REASON_COST) end,true,LOCATION_PZONE)
 W.single(c,EFFECT_INDESTRUCTABLE_BATTLE,1)
 W.mat(c,function(rc)
 local e=W.pop(rc,"set",true,LOCATION_MZONE,false,function(tc) return tc:IsFaceup() and tc:IsCanTurnSet() end,nil,Cost.DetachFromSelf(2),id,LOCATION_MZONE,function(e,tp,tc) W.single(tc,EFFECT_CANNOT_CHANGE_POSITION,1,nil,W.RESET-RESET_TURN_SET) end);e:SetReset(W.RESET)
 end)
end
