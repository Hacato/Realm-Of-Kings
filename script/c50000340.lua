--Driving Faster
local s,id=GetID()
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetCategory(CATEGORY_ATKCHANGE)
 e:SetType(EFFECT_TYPE_ACTIVATE)
 e:SetCode(EVENT_FREE_CHAIN)
 e:SetProperty(EFFECT_FLAG_CARD_TARGET|EFFECT_FLAG_DAMAGE_STEP)
 e:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
 e:SetCondition(function() return Duel.GetCurrentPhase()~=PHASE_DAMAGE or not Duel.IsDamageCalculated() end)
 e:SetTarget(s.target)
 e:SetOperation(s.operation)
 c:RegisterEffect(e)
 aux.GlobalCheck(s,function()
  local ge=Effect.CreateEffect(c)
  ge:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
  ge:SetCode(EVENT_BATTLE_DESTROYING)
  ge:SetOperation(s.mark)
  Duel.RegisterEffect(ge,0)
 end)
end
function s.mark(e,tp,eg,ep,ev,re,r,rp)
 for tc in eg:Iter() do
  if tc:IsLocation(LOCATION_MZONE) then tc:RegisterFlagEffect(id,RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END,0,1) end
 end
end
function s.filter(c)
 return c:IsFaceup() and c:GetFlagEffect(id)>0
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and s.filter(chkc) end
 if chk==0 then return Duel.IsExistingTarget(s.filter,tp,LOCATION_MZONE,0,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)
 Duel.SelectTarget(tp,s.filter,tp,LOCATION_MZONE,0,1,1,nil)
end
function s.operation(e,tp)
 local tc=Duel.GetFirstTarget()
 local c=e:GetHandler()
 if not tc:IsRelateToEffect(e) or not tc:IsFaceup() then return end
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_SINGLE)
 e1:SetCode(EFFECT_UPDATE_ATTACK)
 e1:SetValue(800)
 e1:SetReset(RESET_EVENT|RESETS_STANDARD)
 tc:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetType(EFFECT_TYPE_SINGLE)
 e2:SetCode(EFFECT_EXTRA_ATTACK)
 e2:SetValue(1)
 e2:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END)
 tc:RegisterEffect(e2)
end
