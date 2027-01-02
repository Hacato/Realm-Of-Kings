Duel.LoadScript("msmm-later.lua")
local s,id=GetID()
local M=MSMM_LATER
s.listed_series={0x995}
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetDescription(aux.Stringid(id,0))
 e:SetCategory(CATEGORY_DISABLE)
 e:SetType(EFFECT_TYPE_ACTIVATE)
 e:SetCode(EVENT_FREE_CHAIN)
 e:SetProperty(EFFECT_FLAG_CARD_TARGET)
 e:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
 e:SetCondition(function(e,tp) return Duel.IsTurnPlayer(tp) end)
 e:SetTarget(s.target)
 e:SetOperation(s.operation)
 c:RegisterEffect(e)
 local e1=Effect.CreateEffect(c)
 e1:SetDescription(aux.Stringid(id,1))
 e1:SetCategory(CATEGORY_DISABLE|CATEGORY_TODECK)
 e1:SetType(EFFECT_TYPE_ACTIVATE)
 e1:SetCode(EVENT_CHAINING)
 e1:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
 e1:SetCondition(function(e,tp,eg,ep,ev,re,r,rp) return Duel.IsTurnPlayer(1-tp) and rp==1-tp and Duel.IsChainDisablable(ev) end)
 e1:SetCost(s.cost)
 e1:SetOperation(function(e,tp,eg,ep,ev) Duel.NegateEffect(ev) end)
 c:RegisterEffect(e1)
end
function s.disabled(c,e) return c:IsFaceup() and c:IsCanBeDisabledByEffect(e) end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsControler(1-tp) and chkc:IsOnField() and s.disabled(chkc,e) end
 if chk==0 then return Duel.IsExistingTarget(s.disabled,tp,0,LOCATION_ONFIELD,1,nil,e) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_NEGATE)
 Duel.SelectTarget(tp,s.disabled,tp,0,LOCATION_ONFIELD,1,1,nil,e)
end
function s.operation(e,tp)
 local tc=Duel.GetFirstTarget()
 if not tc or not tc:IsRelateToEffect(e) or not s.disabled(tc,e) then return end
 Duel.NegateRelatedChain(tc,RESET_TURN_SET)
 local e1=Effect.CreateEffect(e:GetHandler())
 e1:SetType(EFFECT_TYPE_SINGLE)
 e1:SetCode(EFFECT_DISABLE)
 e1:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END|RESET_OPPO_TURN)
 tc:RegisterEffect(e1)
 local e2=e1:Clone();e2:SetCode(EFFECT_DISABLE_EFFECT);e2:SetValue(RESET_TURN_SET);tc:RegisterEffect(e2)
 if Duel.GetLocationCount(tp,LOCATION_SZONE)>0 and Duel.IsExistingMatchingCard(M.canplace,tp,LOCATION_HAND|LOCATION_GRAVE,0,1,nil) and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOFIELD)
  local g=Duel.SelectMatchingCard(tp,M.canplace,tp,LOCATION_HAND|LOCATION_GRAVE,0,1,1,nil)
  if #g>0 then M.place(e,tp,g:GetFirst()) end
 end
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 local f=function(c) return M.sgirl(c) and c:IsAbleToDeckAsCost() end
 if chk==0 then return Duel.IsExistingMatchingCard(f,tp,LOCATION_SZONE,0,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
 Duel.SendtoDeck(Duel.SelectMatchingCard(tp,f,tp,LOCATION_SZONE,0,1,1,nil),nil,SEQ_DECKSHUFFLE,REASON_COST)
end
