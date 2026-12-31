local s,id=GetID()
Duel.LoadScript("witchcrafter_legacy.lua")
local W=WitchLegacy
s.listed_series={W.SET,W.RUM,W.RDM}
function s.initial_effect(c)
 W.xyzbase(c,5,2);W.pendsearch(c,id,W.rankspell,LOCATION_DECK|LOCATION_GRAVE)
 W.effect(c,EFFECT_TYPE_IGNITION,nil,LOCATION_MZONE,nil,true,function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return #W.pzones(tp,true)>0 or W.pfree(tp)>0 end end,function(e,tp) local g=W.pzones(tp,true);if #g>0 then Duel.Destroy(g,REASON_EFFECT) end;if c:IsRelateToEffect(e) and W.pfree(tp)>0 and Duel.MoveToField(c,tp,tp,LOCATION_PZONE,POS_FACEUP,true) then W.add(tp,W.mon,LOCATION_EXTRA) end end,nil,nil,CATEGORY_DESTROY|CATEGORY_TOHAND)
 W.effect(c,EFFECT_TYPE_IGNITION,nil,LOCATION_MZONE,nil,true,function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return c:GetOverlayCount()>0 end end,function(e,tp) local n=c:GetOverlayCount()*300;if n>0 and Duel.Damage(1-tp,n,REASON_EFFECT)>0 then Duel.Recover(tp,n,REASON_EFFECT) end end,nil,nil,CATEGORY_DAMAGE|CATEGORY_RECOVER)
 W.effect(c,EFFECT_TYPE_QUICK_O,EVENT_FREE_CHAIN,LOCATION_MZONE,nil,true,function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.IsExistingTarget(Card.IsFaceup,tp,LOCATION_MZONE,LOCATION_MZONE,1,c) end;Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET);Duel.SelectTarget(tp,Card.IsFaceup,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,c) end,function(e,tp) local tc=Duel.GetFirstTarget();if c:IsRelateToEffect(e) and tc and tc:IsRelateToEffect(e) and tc:IsFaceup() then W.single(c,EFFECT_UPDATE_ATTACK,math.max(0,math.floor(tc:GetBaseAttack()/2)),nil,W.ENDRESET);if tc:IsOriginalType(TYPE_EFFECT) then c:CopyEffect(tc:GetOriginalCode(),W.ENDRESET,1) end end end,nil,Cost.DetachFromSelf(1),CATEGORY_ATKCHANGE,EFFECT_FLAG_CARD_TARGET)
end
