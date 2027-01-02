--Power of the Underground - RESET
local COUNTER_LV=0x1950
local s,id=GetID()
function s.initial_effect(c)
	--Activate
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_TODECK)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
end
s.counter_place_list={COUNTER_LV}
s.listed_names={210144001}
s.listed_series={0x0f4a}
function s.filter(c)
	return c:IsFaceup() and c:IsCode(210144001)
end
function s.tdfilter(c)
	return c:IsSetCard(0x0f4a) and c:IsMonster() and c:IsAbleToDeck()
end
function s.spfilter(c,e,tp)
	return c:IsSetCard(0x0f4a) and c:IsMonster() and c:HasLevel() and c:IsLevelBelow(5) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.chkfilter(c)
	return c:IsSetCard(0x0f4a) and c:IsMonster() and c:IsLocation(LOCATION_DECK+LOCATION_EXTRA)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local g=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.tdfilter),tp,LOCATION_MZONE+LOCATION_GRAVE,0,nil)
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_MZONE) and s.filter(chkc) end
	if chk==0 then return Duel.IsExistingTarget(s.filter,tp,LOCATION_MZONE,0,1,nil) and #g>0 end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)
	Duel.SelectTarget(tp,s.filter,tp,LOCATION_MZONE,0,1,1,nil)
	Duel.SetOperationInfo(0,CATEGORY_TODECK,g,#g,tp,LOCATION_DECK)
 if Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_DECK,0,1,nil,e,tp) or g:IsExists(function(tc) return tc:HasLevel() and tc:IsLevelBelow(5) and not tc:IsType(TYPE_EXTRA) end,1,nil) then
  Duel.SetPossibleOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
 end
end
function s.activate(e,tp,eg,ep,ev,re,r,rp)
 local tc=Duel.GetFirstTarget()
 local g=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.tdfilter),tp,LOCATION_MZONE|LOCATION_GRAVE,0,nil)
 local fct=0
 if #g>0 then
  local hidden=g:Filter(function(c) return c:IsLocation(LOCATION_MZONE) and c:IsFacedown() end,nil)
  if #hidden>0 then Duel.ConfirmCards(1-tp,hidden) end
  Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
  fct=Duel.GetOperatedGroup():FilterCount(s.chkfilter,nil)
 end
 local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
 if Duel.IsPlayerAffectedByEffect(tp,CARD_BLUEEYES_SPIRIT) then ft=math.min(ft,1) end
 local spg=Duel.GetMatchingGroup(s.spfilter,tp,LOCATION_DECK,0,nil,e,tp)
 local max=math.min(fct,ft,spg:GetClassCount(Card.GetCode))
 if max>0 and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then
  local sc=aux.SelectUnselectGroup(spg,e,tp,1,max,aux.dncheck,1,tp,HINTMSG_SPSUMMON)
  if #sc>0 then Duel.BreakEffect(); Duel.SpecialSummon(sc,0,tp,tp,false,false,POS_FACEUP) end
 end
 if tc and tc:IsRelateToEffect(e) and tc:IsFaceup() then
  local ct=tc:GetCounter(COUNTER_LV)
  if ct>0 then tc:RemoveCounter(tp,COUNTER_LV,ct,REASON_EFFECT) end
 end
end
