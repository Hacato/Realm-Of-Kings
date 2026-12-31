Duel.LoadScript("msmm-later.lua")
local s,id=GetID()
local M=MSMM_LATER
s.listed_series={0x995,0x2995}
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_ACTIVATE)
 e:SetCode(EVENT_FREE_CHAIN)
 e:SetCategory(CATEGORY_SPECIAL_SUMMON)
 e:SetCountLimit(1,id)
 e:SetCost(s.cost)
 e:SetTarget(s.target)
 e:SetOperation(s.operation)
 c:RegisterEffect(e)
 local e1=Effect.CreateEffect(c)
 e1:SetDescription(aux.Stringid(id,1))
 e1:SetType(EFFECT_TYPE_IGNITION)
 e1:SetRange(LOCATION_GRAVE)
 e1:SetCountLimit(1,{id,1})
 e1:SetCondition(aux.exccon)
 e1:SetCost(aux.bfgcost)
 e1:SetTarget(s.pgtg)
 e1:SetOperation(s.pgop)
 c:RegisterEffect(e1)
end
function s.costfilter(c) return M.girlmonster(c) and c:IsAbleToRemoveAsCost() end
function s.summon(c,e,tp) return M.witch(c) and c:IsMonster() and c:IsCanBeSpecialSummoned(e,0,tp,true,false) end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.costfilter,tp,LOCATION_MZONE,0,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
 Duel.Remove(Duel.SelectMatchingCard(tp,s.costfilter,tp,LOCATION_MZONE,0,1,1,nil),POS_FACEUP,REASON_COST)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>-1 and Duel.IsExistingMatchingCard(s.summon,tp,LOCATION_HAND,0,1,nil,e,tp) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND)
end
function s.operation(e,tp)
 if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local tc=Duel.SelectMatchingCard(tp,s.summon,tp,LOCATION_HAND,0,1,1,nil,e,tp):GetFirst()
 if tc and Duel.SpecialSummon(tc,0,tp,tp,true,false,POS_FACEUP)>0 then
  local e1=Effect.CreateEffect(e:GetHandler())
  e1:SetType(EFFECT_TYPE_SINGLE)
  e1:SetCode(EFFECT_LEAVE_FIELD_REDIRECT)
  e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
  e1:SetValue(LOCATION_REMOVED)
  e1:SetReset(RESET_EVENT|RESETS_REDIRECT)
  tc:RegisterEffect(e1)
 end
end
function s.search(c) return M.witch(c) and c:IsMonster() and c:IsAbleToHand() end
function s.pgtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0 and Duel.IsExistingMatchingCard(M.canplace,tp,LOCATION_GRAVE,0,1,nil) and Duel.IsExistingMatchingCard(s.search,tp,LOCATION_DECK,0,1,nil) end
end
function s.pgop(e,tp)
 if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOFIELD)
 local tc=Duel.SelectMatchingCard(tp,M.canplace,tp,LOCATION_GRAVE,0,1,1,nil):GetFirst()
 if tc and M.place(e,tp,tc) then
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
  M.search(tp,Duel.SelectMatchingCard(tp,s.search,tp,LOCATION_DECK,0,1,1,nil))
 end
end
