local s,id=GetID()
Duel.LoadScript("witchcrafter_legacy.lua")
local W=WitchLegacy
s.listed_series={W.SET,W.RUM,W.RDM}
function s.initial_effect(c)
 local f=aux.FaceupFilter(W.mon)
 W.effect(c,EFFECT_TYPE_ACTIVATE,EVENT_FREE_CHAIN,nil,nil,nil,function(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingTarget(f,tp,LOCATION_MZONE,0,2,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET);local g=Duel.SelectTarget(tp,f,tp,LOCATION_MZONE,0,1,1,nil);Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET);local g2=Duel.SelectTarget(tp,f,tp,LOCATION_MZONE,0,1,1,g:GetFirst());e:SetLabelObject(g:GetFirst())
 end,function(e,tp) local a=e:GetLabelObject();local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS);local b=(g-a):GetFirst();if not a or not b or not a:IsRelateToEffect(e) or not b:IsRelateToEffect(e) then return end
 W.single(a,EFFECT_UPDATE_ATTACK,b:GetAttack(),nil,W.ENDRESET);W.single(b,EFFECT_CANNOT_ATTACK,1,nil,W.ENDRESET)
 W.grant(b,EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_F,EVENT_BATTLE_START,nil,nil,nil,function(e,tp) local tc=b:GetBattleTarget();if tc and tc:IsControler(1-tp) then Duel.Remove(tc,POS_FACEUP,REASON_EFFECT) end end,nil,nil,CATEGORY_REMOVE):SetReset(W.ENDRESET)
 end,nil,nil,CATEGORY_ATKCHANGE,EFFECT_FLAG_CARD_TARGET)
end
