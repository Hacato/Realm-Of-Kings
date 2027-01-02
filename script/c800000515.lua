--Icelyn the Hyper Assistant
--Original creator supplied card; TCG implementation: Maren Vale
local s,id=GetID()

local ASSIST=0x1a06
local SUPER=800000514
function s.initial_effect(c)
 local e1=Effect.CreateEffect(c)
 e1:SetDescription(aux.Stringid(id,0))
 e1:SetCategory(CATEGORY_TOHAND|CATEGORY_SEARCH|CATEGORY_SPECIAL_SUMMON)
 e1:SetType(EFFECT_TYPE_QUICK_O)
 e1:SetCode(EVENT_FREE_CHAIN)
 e1:SetRange(LOCATION_HAND|LOCATION_MZONE)
 e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER|TIMING_MAIN_END)
 e1:SetCountLimit(1,id)
 e1:SetCondition(function() return Duel.IsMainPhase() end)
 e1:SetCost(Cost.SelfTribute)
 e1:SetTarget(s.tg)
 e1:SetOperation(s.op)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,2))
 e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
 e2:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
 e2:SetCode(EVENT_TO_GRAVE)
 e2:SetRange(LOCATION_GRAVE)
 e2:SetProperty(EFFECT_FLAG_DELAY|EFFECT_FLAG_DAMAGE_STEP)
 e2:SetCountLimit(1,{id,1})
 e2:SetTarget(s.sptg)
 e2:SetOperation(s.spop)
 c:RegisterEffect(e2)
end
s.listed_series={ASSIST}
s.listed_names={SUPER,24094653,800000513}
function s.spfilter(c,e,tp) return c:IsCode(SUPER) and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_DECK|LOCATION_GRAVE,0,1,nil,e,tp) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK|LOCATION_GRAVE)
end
function s.spop(e,tp)
 if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.spfilter),tp,LOCATION_DECK|LOCATION_GRAVE,0,1,1,nil,e,tp)
 if #g>0 then Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP) end
end

local POLY={24094653,24094654,24094655,27847700}
local MAXIMUM=800000513
function s.thfilter(c)
 return c:IsMonster() and c:IsSetCard(ASSIST) and c:IsAbleToHand()
end
function s.fusionfilter(c)
 return c:IsSpell() and (c:IsSetCard(SET_FUSION) or c:GetOriginalCode()==MAXIMUM) and c:IsAbleToHand()
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then
  -- The tributed Assistant itself becomes a valid search choice if it can reach the GY.
  return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK|LOCATION_GRAVE,0,1,nil) or e:GetHandler():IsAbleToGraveAsCost()
 end
 Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK|LOCATION_GRAVE)
 Duel.SetPossibleOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK|LOCATION_GRAVE)
 Duel.SetPossibleOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
function s.eligible(c,e,tp,eg,ep,ev,re,r,rp)
 if not c:IsDiscardable(REASON_EFFECT) then return false end
 local code=c:GetOriginalCode()
 for _,v in ipairs(POLY) do
  if code==v then return Fusion.SummonEffTG()(e,tp,eg,ep,ev,re,r,rp,0) end
 end
 if code==MAXIMUM then
  if not c800000513 or not c800000513.can_copy then Duel.LoadScript('c800000513.lua') end
  return c800000513 and c800000513.can_copy and c800000513.can_copy(e,tp,eg,ep,ev,re,r,rp)
 end
 return false
end
function s.op(e,tp,eg,ep,ev,re,r,rp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.thfilter),tp,LOCATION_DECK|LOCATION_GRAVE,0,1,1,nil)
 if #g==0 or Duel.SendtoHand(g,nil,REASON_EFFECT)==0 or not g:GetFirst():IsLocation(LOCATION_HAND) then return end
 Duel.ConfirmCards(1-tp,g)
 if not Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.fusionfilter),tp,LOCATION_DECK|LOCATION_GRAVE,0,1,nil) or not Duel.SelectYesNo(tp,aux.Stringid(id,0)) then return end
 Duel.BreakEffect()
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 local sg=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.fusionfilter),tp,LOCATION_DECK|LOCATION_GRAVE,0,1,1,nil)
 if #sg==0 or Duel.SendtoHand(sg,nil,REASON_EFFECT)==0 then return end
 local tc=sg:GetFirst()
 if not tc:IsLocation(LOCATION_HAND) then return end
 Duel.ConfirmCards(1-tp,tc)
 if not s.eligible(tc,e,tp,eg,ep,ev,re,r,rp) or not Duel.SelectYesNo(tp,aux.Stringid(id,1)) then return end
 local code=tc:GetOriginalCode()
 if Duel.SendtoGrave(tc,REASON_EFFECT|REASON_DISCARD)==0 then return end
 Duel.BreakEffect()
 if code==MAXIMUM then
  c800000513.copy_fusion(e,tp,eg,ep,ev,re,r,rp)
 else
  Fusion.SummonEffOP()(e,tp,eg,ep,ev,re,r,rp)
 end
end
