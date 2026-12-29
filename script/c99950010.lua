Duel.LoadScript("msmm-utility.lua")
--MSMM Let's Make A Contract
--Scripted by Raivost
function c99950010.initial_effect(c)
  --(1) Special Summon 1
  local e1=Effect.CreateEffect(c)
  e1:SetDescription(aux.Stringid(99950010,0))
  e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
  e1:SetType(EFFECT_TYPE_ACTIVATE)
  e1:SetCode(EVENT_FREE_CHAIN)
  e1:SetTarget(c99950010.sptg1)
  e1:SetOperation(c99950010.spop1)
  c:RegisterEffect(e1)
  --(2) Special Summon 2
  local e2=Effect.CreateEffect(c)
  e2:SetDescription(aux.Stringid(99950010,1))
  e2:SetCategory(CATEGORY_TODECK+CATEGORY_SPECIAL_SUMMON)
  e2:SetType(EFFECT_TYPE_IGNITION)
  e2:SetRange(LOCATION_GRAVE)
  e2:SetCondition(aux.exccon)
  e2:SetTarget(c99950010.sptg2)
  e2:SetOperation(c99950010.spop2)
  c:RegisterEffect(e2)
end
-- Modern material selection, excluding the monster being summoned.
function c99950010.sptg1(e,tp,eg,ep,ev,re,r,rp,chk)
 return MSMM.target(e,tp,chk,"contract")
end
function c99950010.spop1(e,tp,eg,ep,ev,re,r,rp)
 MSMM.summon(e,tp,"contract")
end
function c99950010.sptg2(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return e:GetHandler():IsAbleToDeck() and MSMM.target(e,tp,0,"grave") end
 MSMM.target(e,tp,1,"grave")
end
function c99950010.spop2(e,tp,eg,ep,ev,re,r,rp)
 local c=e:GetHandler()
 if c:IsRelateToEffect(e) and Duel.SendtoDeck(c,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)>0 then MSMM.summon(e,tp,"grave") end
end
