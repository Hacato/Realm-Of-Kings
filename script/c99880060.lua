-- KNSB Steal
local s,id=GetID()
Duel.LoadScript('rok-knsb.lua')
local k=ROK_KNSB
function s.initial_effect(c)
 k.init(c)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_ACTIVATE)
 e:SetCode(EVENT_FREE_CHAIN)
 e:SetCategory(CATEGORY_TOHAND+CATEGORY_ATKCHANGE)
 e:SetTarget(function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.GetFieldGroupCount(tp,0,LOCATION_HAND)>0 and Duel.IsExistingMatchingCard(Card.IsFaceup,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) end end)
 e:SetOperation(s.op)
 c:RegisterEffect(e)
end
function s.op(e,tp)
 local g=Duel.GetFieldGroup(tp,0,LOCATION_HAND)
 if #g==0 then return end
 local sg=g:RandomSelect(tp,1)
 if Duel.SendtoHand(sg,tp,REASON_EFFECT)>0 then
  Duel.ConfirmCards(1-tp,sg)
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)
  local tc=Duel.SelectMatchingCard(tp,Card.IsFaceup,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil):GetFirst()
  if tc then k.changeatk(tc,e:GetHandler(),-500,RESET_PHASE+PHASE_END) end
 end
end
