--Royal Guards of the Underground - Snowdin Canine Unit
local s,id=GetID()
function s.initial_effect(c)
	--Apply various effects
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TOHAND+CATEGORY_SEARCH+CATEGORY_ATKCHANGE+CATEGORY_TODECK)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_DAMAGE_STEP)
	e1:SetHintTiming(TIMING_DAMAGE_STEP)
	e1:SetCondition(s.condition)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
end
s.listed_names={210144053}
s.listed_series={0x0f4a,0x0f4d}
function s.cfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x0f4d)
end
function s.count(tp)
 return Duel.GetMatchingGroup(s.cfilter,tp,LOCATION_MZONE,0,nil):GetClassCount(Card.GetCode)
end
function s.condition(e,tp)
 local ct=s.count(tp)
 return ct>0 and (Duel.GetCurrentPhase()~=PHASE_DAMAGE or (ct>=3 and not Duel.IsDamageCalculated()))
end
function s.spfilter(c,e,tp)
 return c:IsSetCard(0x0f4a) and c:IsMonster() and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.thfilter(c)
 return c:IsCode(210144053) and c:IsAbleToHand()
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 local ct=s.count(tp)
 local b1=ct>=1 and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_HAND,0,1,nil,e,tp)
 local b2=ct>=2 and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.thfilter),tp,LOCATION_DECK|LOCATION_GRAVE,0,1,nil)
 local b3=ct>=3
 local b4=ct>=4 and Duel.IsExistingMatchingCard(Card.IsAbleToDeck,tp,0,LOCATION_ONFIELD,1,nil)
 if chk==0 then return b1 or b2 or b3 or b4 end
 if b1 then Duel.SetPossibleOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND) end
 if b2 then Duel.SetPossibleOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK|LOCATION_GRAVE) end
 if b4 then Duel.SetPossibleOperationInfo(0,CATEGORY_TODECK,nil,1,1-tp,LOCATION_ONFIELD) end
end
function s.activate(e,tp,eg,ep,ev,re,r,rp)
 local ct=s.count(tp)
 if ct>=1 and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then
  local g=Duel.GetMatchingGroup(s.spfilter,tp,LOCATION_HAND,0,nil,e,tp)
  if #g>0 then Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON); Duel.SpecialSummon(g:Select(tp,1,1,nil),0,tp,tp,false,false,POS_FACEUP) end
 end
 if ct>=2 then
  local g=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.thfilter),tp,LOCATION_DECK|LOCATION_GRAVE,0,nil)
  if #g>0 then Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND); local sg=g:Select(tp,1,1,nil); if Duel.SendtoHand(sg,nil,REASON_EFFECT)>0 then Duel.ConfirmCards(1-tp,sg) end end
 end
 if ct>=3 then
  local e1=Effect.CreateEffect(e:GetHandler())
  e1:SetType(EFFECT_TYPE_FIELD)
  e1:SetCode(EFFECT_UPDATE_ATTACK)
  e1:SetTargetRange(LOCATION_MZONE,0)
  e1:SetValue(1000)
  e1:SetTarget(aux.TargetBoolFunction(Card.IsSetCard,0x0f4d))
  e1:SetReset(RESET_PHASE|PHASE_END)
  Duel.RegisterEffect(e1,tp)
 end
 if ct>=4 then
  local g=Duel.GetMatchingGroup(Card.IsAbleToDeck,tp,0,LOCATION_ONFIELD,nil)
  if #g>0 then Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK); Duel.SendtoDeck(g:Select(tp,1,1,nil),nil,SEQ_DECKSHUFFLE,REASON_EFFECT) end
 end
end
