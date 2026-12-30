--Sani Telethia
local s,id=GetID()
function s.initial_effect(c)
 c:EnableReviveLimit()
 Synchro.AddProcedure(c,nil,1,1,Synchro.NonTuner(function(c) return c:IsAttribute(ATTRIBUTE_WIND) end),1,99)
 local e=Effect.CreateEffect(c)
 e:SetCategory(CATEGORY_DAMAGE|CATEGORY_TOHAND)
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetRange(LOCATION_MZONE)
 e:SetProperty(EFFECT_FLAG_CARD_TARGET)
 e:SetCountLimit(1)
 e:SetTarget(s.target)
 e:SetOperation(s.operation)
 c:RegisterEffect(e)
 local e1=Effect.CreateEffect(c)
 e1:SetCategory(CATEGORY_RECOVER)
 e1:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_F)
 e1:SetCode(EVENT_PHASE|PHASE_END)
 e1:SetRange(LOCATION_MZONE)
 e1:SetCountLimit(1,id)
 e1:SetCondition(s.reccon)
 e1:SetTarget(s.rectg)
 e1:SetOperation(s.recop)
 c:RegisterEffect(e1)
 aux.GlobalCheck(s,function()
  s.damage={[0]=0,[1]=0}
  s.turn=-1
  local ge=Effect.CreateEffect(c)
  ge:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
  ge:SetCode(EVENT_DAMAGE)
  ge:SetOperation(s.registerdamage)
  Duel.RegisterEffect(ge,0)
 end)
end
function s.filter(c)
 return c:IsRace(RACE_WYRM) and (not c:IsLocation(LOCATION_REMOVED) or c:IsFaceup()) and c:IsAbleToHand()
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsLocation(LOCATION_GRAVE|LOCATION_REMOVED) and chkc:IsControler(tp) and s.filter(chkc) end
 if chk==0 then return Duel.IsExistingTarget(s.filter,tp,LOCATION_GRAVE|LOCATION_REMOVED,0,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 local g=Duel.SelectTarget(tp,s.filter,tp,LOCATION_GRAVE|LOCATION_REMOVED,0,1,1,nil)
 Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,tp,math.max(g:GetFirst():GetBaseAttack(),0))
 Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,tp,0)
end
function s.operation(e,tp,eg,ep,ev,re,r,rp)
 local tc=Duel.GetFirstTarget()
 if tc:IsRelateToEffect(e) and Duel.Damage(tp,math.max(tc:GetBaseAttack(),0),REASON_EFFECT)>0 then
  Duel.SendtoHand(tc,nil,REASON_EFFECT)
  Duel.ConfirmCards(1-tp,tc)
 end
end
function s.registerdamage(e,tp,eg,ep,ev,re,r,rp)
 local turn=Duel.GetTurnCount()
 if s.turn~=turn then s.turn=turn;s.damage[0]=0;s.damage[1]=0 end
 if (r&REASON_EFFECT)~=0 then s.damage[ep]=s.damage[ep]+ev end
end
function s.value(tp)
 return s.turn==Duel.GetTurnCount() and s.damage[tp]//2 or 0
end
function s.reccon(e,tp) return s.value(tp)>0 end
function s.rectg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
 Duel.SetTargetPlayer(tp)
 Duel.SetOperationInfo(0,CATEGORY_RECOVER,nil,0,tp,s.value(tp))
end
function s.recop(e,tp)
 Duel.Recover(tp,s.value(tp),REASON_EFFECT)
end
