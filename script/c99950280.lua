Duel.LoadScript("msmm-utility.lua")
--MSMM Magia, Supreme Wish 
--Scripted by Raivost
function c99950280.initial_effect(c)
  --(1) Special Summon
  local e1=Effect.CreateEffect(c)
  e1:SetDescription(aux.Stringid(99950280,0))
  e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
  e1:SetType(EFFECT_TYPE_ACTIVATE)
  e1:SetCode(EVENT_FREE_CHAIN)
  e1:SetCountLimit(1,99950280,EFFECT_COUNT_CODE_DUEL)
  e1:SetCondition(c99950280.spcon)
  e1:SetTarget(c99950280.sptg)
  e1:SetOperation(c99950280.spop)
  c:RegisterEffect(e1)
  --(2) Shuffle
  local e2=Effect.CreateEffect(c)
  e2:SetDescription(aux.Stringid(99950280,1))
  e2:SetCategory(CATEGORY_TODECK)
  e2:SetType(EFFECT_TYPE_IGNITION)
  e2:SetRange(LOCATION_GRAVE)
  e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
  e2:SetCondition(aux.exccon)
  e2:SetCost(aux.bfgcost)
  e2:SetTarget(c99950280.tdtg)
  e2:SetOperation(c99950280.tdop)
  c:RegisterEffect(e2)
  --(3) Ritual Summon count
  if not c99950280.global_check then
    c99950280.global_check=true
    c99950280[0]=0
    c99950280[1]=0
    local e3=Effect.CreateEffect(c)
    e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
    e3:SetCode(EVENT_SPSUMMON_SUCCESS)
    e3:SetOperation(c99950280.checkop)
    Duel.RegisterEffect(e3,0)
  end
end
--(1) Special summon
function c99950280.spcon(e,tp,eg,ep,ev,re,r,rp)
    return c99950280[tp]>4
end
function c99950280.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk~=0 then Duel.SetChainLimit(aux.FALSE) end
 return MSMM.target(e,tp,chk,"magia")
end
function c99950280.spop(e,tp,eg,ep,ev,re,r,rp)
 MSMM.summon(e,tp,"magia")
end
--(2) Shuffle
function c99950280.tdfilter(c)
  return c:IsSetCard(0x995) and (c:GetOriginalType()&0x81)==0x81 and c:IsAbleToDeck()
end
function c99950280.tdtg(e,tp,eg,ep,ev,re,r,rp,chk)
  if chk==0 then return Duel.IsExistingMatchingCard(c99950280.tdfilter,tp,LOCATION_REMOVED,0,1,nil) 
  and Duel.IsPlayerCanDraw(tp,1) end
  local g=Duel.GetMatchingGroup(c99950280.tdfilter,tp,LOCATION_REMOVED,0,nil)
  Duel.Hint(HINT_OPSELECTED,1-tp,e:GetDescription())
  Duel.SetOperationInfo(0,CATEGORY_TODECK,g,1,0,0)
end
function c99950280.tdop(e,tp,eg,ep,ev,re,r,rp)
  local g=Duel.GetMatchingGroup(c99950280.tdfilter,tp,LOCATION_REMOVED,0,nil)
  if Duel.SendtoDeck(g,nil,2,REASON_EFFECT)~=0 then
  Duel.ShuffleDeck(tp)
    Duel.Draw(tp,1,REASON_EFFECT)
  end
end
--(3) Ritual Summon count
function c99950280.checkop(e,tp,eg,ep,ev,re,r,rp)
  local tc=eg:GetFirst()
  while tc do
    if tc:IsSetCard(0x995) and tc:GetOriginalLevel()==5 and (tc:GetType()&0x81)==0x81
    and (tc:GetSummonType()&SUMMON_TYPE_RITUAL)==SUMMON_TYPE_RITUAL then
      local p=tc:GetSummonPlayer()
      c99950280[p]=c99950280[p]+1
    end
    tc=eg:GetNext()
  end
end