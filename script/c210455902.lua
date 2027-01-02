--Chrysalis Neos
local s,id=GetID()
function s.initial_effect(c)
	--Special summon
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCost(s.spcost)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
    --To deck and special summon
    local e2=Effect.CreateEffect(c)
	e2:SetCategory(CATEGORY_TODECK+CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_IGNITION)
    e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetRange(LOCATION_GRAVE)
    e2:SetCountLimit(1,id)
	e2:SetCost(s.tdcost)
	e2:SetTarget(s.tdtg)
	e2:SetOperation(s.tdop)
	c:RegisterEffect(e2)
end
s.listed_names={CARD_NEOS,42015635}
s.listed_series={0x1f}
function s.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsReleasable() end
	Duel.Release(e:GetHandler(),REASON_COST)
end
function s.neosfilter(c,e,tp)
	return c:IsCode(CARD_NEOS) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
	if e:GetHandler():GetSequence()<5 then ft=ft+1 end
	if chk==0 then return ft>0 and Duel.IsExistingMatchingCard(s.neosfilter,tp,LOCATION_HAND+LOCATION_DECK,0,1,nil,e,tp) end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND+LOCATION_DECK)
end
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local g=Duel.SelectMatchingCard(tp,s.neosfilter,tp,LOCATION_HAND+LOCATION_DECK,0,1,1,nil,e,tp)
	if #g>0 and Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)>0 then
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		e1:SetRange(LOCATION_MZONE)
		e1:SetCode(EVENT_PHASE+PHASE_END)
		e1:SetCountLimit(1)
        e1:SetCondition(s.con)
        e1:SetOperation(s.op)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		g:GetFirst():RegisterEffect(e1)
	end
end
function s.con(e,tp,eg,ep,ev,re,r,rp)
    return not Duel.IsEnvironment(42015635)
end
function s.op(e,tp,eg,ep,ev,re,r,rp)
	Duel.SendtoDeck(e:GetHandler(),nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
end
function s.tdcost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return e:GetHandler():IsAbleToDeckAsCost() end
 Duel.SendtoDeck(e:GetHandler(),nil,SEQ_DECKSHUFFLE,REASON_COST)
end
function s.tdfilter(c,e)
 return c:IsSetCard(0x1f) and c:IsMonster() and c:IsAbleToDeck() and c:IsCanBeEffectTarget(e)
end
function s.spfilter(c,e,tp,excluded)
 return c:IsSetCard(0x1f) and c:IsMonster() and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
 and not s.excludedcode(c,excluded)
end
function s.excludedcode(c,names)
 for code in pairs(names) do if c:IsCode(code) then return true end end
 return false
end
function s.excluded(g)
 local names={}
 for tc in g:Iter() do
  local a,b=tc:GetCode()
  names[a]=true
  if b then names[b]=true end
 end
 return names
end
function s.distinct(g)
 local names={}
 for tc in g:Iter() do
  if s.excludedcode(tc,names) then return false end
  local a,b=tc:GetCode()
  names[a]=true
  if b then names[b]=true end
 end
 return true
end
function s.spcheck(sg,e,tp,mg)
 if not s.distinct(sg) or #sg>Duel.GetLocationCount(tp,LOCATION_MZONE) then return false end
 local pool=Duel.GetMatchingGroup(s.spfilter,tp,LOCATION_DECK,0,nil,e,tp,s.excluded(sg))
 return aux.SelectUnselectGroup(pool,e,tp,#sg,#sg,s.distinct,0)
end
function s.tdtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return false end
 local c=e:GetHandler()
 local g=Duel.GetMatchingGroup(s.tdfilter,tp,LOCATION_GRAVE,0,c,e)
 local ct=math.min(3,Duel.GetLocationCount(tp,LOCATION_MZONE))
 if Duel.IsPlayerAffectedByEffect(tp,CARD_BLUEEYES_SPIRIT) then ct=math.min(ct,1) end
 if chk==0 then return ct>0 and aux.SelectUnselectGroup(g,e,tp,1,ct,s.spcheck,0) end
 local sg=aux.SelectUnselectGroup(g,e,tp,1,ct,s.spcheck,1,tp,HINTMSG_TODECK)
 Duel.SetTargetCard(sg)
 Duel.SetOperationInfo(0,CATEGORY_TODECK,sg,#sg,0,0)
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,#sg,tp,LOCATION_DECK)
end
function s.tdop(e,tp,eg,ep,ev,re,r,rp)
 local g=Duel.GetTargetCards(e):Filter(aux.NecroValleyFilter(Card.IsAbleToDeck),nil)
 if #g==0 then return end
 local names=s.excluded(g)
 if Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)==0 then return end
 local returned=Duel.GetOperatedGroup():Filter(function(c) return c:IsLocation(LOCATION_DECK|LOCATION_EXTRA) end,nil)
 local ct=#returned
 if ct==0 or ct>Duel.GetLocationCount(tp,LOCATION_MZONE) or (ct>1 and Duel.IsPlayerAffectedByEffect(tp,CARD_BLUEEYES_SPIRIT)) then return end
 local pool=Duel.GetMatchingGroup(s.spfilter,tp,LOCATION_DECK,0,nil,e,tp,names)
 if not aux.SelectUnselectGroup(pool,e,tp,ct,ct,s.distinct,0) then return end
 local sg=aux.SelectUnselectGroup(pool,e,tp,ct,ct,s.distinct,1,tp,HINTMSG_SPSUMMON)
 Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP)
end
