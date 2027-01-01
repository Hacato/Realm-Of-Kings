--Astral Accord — Astral Shift
-- Original design: Astra Hacato; implementation: Maren Vale
local s,id=GetID()
local FC=0x1a4
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetDescription(aux.Stringid(id,0))
 e:SetCategory(CATEGORY_REMOVE+CATEGORY_COUNTER)
 e:SetType(EFFECT_TYPE_ACTIVATE)
 e:SetCode(EVENT_FREE_CHAIN)
 e:SetProperty(EFFECT_FLAG_CARD_TARGET)
 e:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
 e:SetTarget(s.tg)
 e:SetOperation(s.op)
 c:RegisterEffect(e)
end
s.listed_names={800000480}
s.listed_series={0x1a04}
function s.filter(c) return c:IsFaceup() and c:IsSetCard(0x1a04) and c:IsAbleToRemove() end
function s.obs(c) return c:IsFaceup() and c:IsCode(800000480) and c:IsCanAddCounter(FC,1) end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_MZONE) and s.filter(chkc) end
 if chk==0 then return Duel.IsExistingTarget(s.filter,tp,LOCATION_MZONE,0,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
 local g=Duel.SelectTarget(tp,s.filter,tp,LOCATION_MZONE,0,1,1,nil)
 Duel.SetOperationInfo(0,CATEGORY_REMOVE,g,1,tp,0)
 Duel.SetPossibleOperationInfo(0,CATEGORY_COUNTER,nil,1,tp,FC)
end
function s.op(e,tp)
 local tc=Duel.GetFirstTarget()
 if tc and tc:IsRelateToEffect(e) and tc:IsFaceup() and aux.RemoveUntil(tc,POS_FACEUP,REASON_EFFECT,PHASE_END,id,e,tp,aux.DefaultFieldReturnOp) then
  local obs=Duel.GetFirstMatchingCard(s.obs,tp,LOCATION_SZONE,0,nil)
  if obs and Duel.SelectYesNo(tp,aux.Stringid(id,1)) then obs:AddCounter(FC,1) end
 end
end
