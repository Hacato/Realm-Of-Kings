--Nordic Relic Andvaranaut
local s,id=GetID()
function s.initial_effect(c)
	--Add to hand and special summon
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
    e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.target)
	e1:SetOperation(s.operation)
	c:RegisterEffect(e1)
    --Synchro Effect
	local e2=Effect.CreateEffect(c)
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_GRAVE)
    e2:SetCountLimit(1,{id,1})
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(s.sctg)
	e2:SetOperation(s.scop)
	c:RegisterEffect(e2)
end
s.listed_series={0x42}
function s.nordicfilter(c)
	return c:IsSetCard(0x42) and c:IsType(TYPE_MONSTER)
end
function s.thfilter(c,e)
 return c:IsSetCard(SET_NORDIC) and c:IsMonster() and c:IsAbleToHand() and (not c:IsLocation(LOCATION_REMOVED) or c:IsFaceup()) and c:IsCanBeEffectTarget(e)
end
function s.spfilter(c,e,tp,lv)
 return c:IsSetCard(SET_NORDIC) and c:IsMonster() and c:IsLevel(lv) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.check(sg,e,tp)
 return Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_HAND+LOCATION_DECK,0,1,nil,e,tp,#sg)
 or sg:IsExists(function(c) return not c:IsType(TYPE_EXTRA) and s.spfilter(c,e,tp,#sg) end,1,nil)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_GRAVE+LOCATION_REMOVED) and s.thfilter(chkc,e) end
 local g=Duel.GetMatchingGroup(s.thfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,nil,e)
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and aux.SelectUnselectGroup(g,e,tp,1,#g,s.check,0) end
 local sg=aux.SelectUnselectGroup(g,e,tp,1,#g,s.check,1,tp,HINTMSG_ATOHAND)
 Duel.SetTargetCard(sg)
 Duel.SetOperationInfo(0,CATEGORY_TOHAND,sg,#sg,0,0)
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND+LOCATION_DECK)
end
function s.operation(e,tp,eg,ep,ev,re,r,rp)
 local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS)
 local lv=#g
 local sg=g:Filter(Card.IsRelateToEffect,nil,e)
 if #sg>0 and Duel.SendtoHand(sg,nil,REASON_EFFECT)>0 and Duel.GetOperatedGroup():IsExists(Card.IsLocation,1,nil,LOCATION_HAND) then
  if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
  local sp=Duel.GetMatchingGroup(s.spfilter,tp,LOCATION_HAND+LOCATION_DECK,0,nil,e,tp,lv)
  if #sp==0 then return end
  Duel.BreakEffect()
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
  Duel.SpecialSummon(sp:Select(tp,1,1,nil),0,tp,tp,false,false,POS_FACEUP)
 end
end
function s.mfilter(c)
	return c:IsSetCard(0x42) and c:IsType(TYPE_MONSTER)
end
function s.checkaddition(tp,sg,sc)
	return sg:IsExists(s.mfilter,1,nil)
end
function s.sctg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		Synchro.CheckAdditional=s.checkaddition
		local res=Duel.IsExistingMatchingCard(Card.IsSynchroSummonable,tp,LOCATION_EXTRA,0,1,nil)
		Synchro.CheckAdditional=nil
		return res
	end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
function s.scop(e,tp,eg,ep,ev,re,r,rp)
	Synchro.CheckAdditional=s.checkaddition
	local g=Duel.GetMatchingGroup(Card.IsSynchroSummonable,tp,LOCATION_EXTRA,0,nil)
	if #g>0 then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
		local sg=g:Select(tp,1,1,nil)
		Duel.SynchroSummon(tp,sg:GetFirst())
	else
		Synchro.CheckAdditional=nil
	end
end