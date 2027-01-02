--Hermos the Red-Eyes Knight
local s,id=GetID()
function s.initial_effect(c)
    --link summon
    c:EnableReviveLimit()
    Link.AddProcedure(c,nil,2,2,s.lcheck)
    --Search
    local e1=Effect.CreateEffect(c)
    e1:SetCategory(CATEGORY_TOHAND)
    e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
    e1:SetCode(EVENT_SPSUMMON_SUCCESS)
    e1:SetProperty(EFFECT_FLAG_DELAY)
    e1:SetCountLimit(1,id)
    e1:SetCondition(s.thcon)
    e1:SetCost(s.thcost)
    e1:SetTarget(s.thtg)
    e1:SetOperation(s.thop)
    c:RegisterEffect(e1)
    --Special summon
    local e2=Effect.CreateEffect(c)
    e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
    e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
    e2:SetCode(EVENT_ATTACK_ANNOUNCE)
    e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
    e2:SetRange(LOCATION_MZONE)
    e2:SetCountLimit(1)
    e2:SetCondition(s.spcon)
    e2:SetTarget(s.sptg)
    e2:SetOperation(s.spop)
    c:RegisterEffect(e2)
end
s.listed_names={CARD_REDEYES_B_DRAGON,46232525}
function s.lcheck(g,lc,sumtype,tp)
	return g:IsExists(Card.IsSummonCode,1,nil,lc,sumtype,tp,CARD_REDEYES_B_DRAGON)
end
function s.thcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_LINK)
end
function s.thfilter(c)
    return c:IsCode(46232525) and c:IsAbleToHand()
end
function s.thfilter2(c)
    return c:IsSetCard(SET_RED_EYES) and c:IsMonster() and c:IsAbleToHand()
end
function s.available(tp,f)
    return Duel.IsExistingMatchingCard(aux.NecroValleyFilter(f),tp,LOCATION_DECK|LOCATION_GRAVE,0,1,nil)
end
function s.disfilter(c,tp)
    if not c:IsDiscardable() then return false end
    local a,b=s.available(tp,s.thfilter),s.available(tp,s.thfilter2)
    if a and b then return true end
    if not c:IsAbleToGraveAsCost() or Duel.IsPlayerAffectedByEffect(tp,EFFECT_NECRO_VALLEY) then return false end
    if Duel.IsExistingMatchingCard(function(x) return x:IsFaceup() and x:IsCode(47355498) and not x:IsDisabled() end,tp,LOCATION_FZONE,LOCATION_FZONE,1,nil) then return false end
    return (a and c:IsSetCard(SET_RED_EYES) and c:IsMonster()) or (b and c:IsCode(46232525))
end
function s.thcost(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsExistingMatchingCard(s.disfilter,tp,LOCATION_HAND,0,1,nil,tp) end
    Duel.DiscardHand(tp,s.disfilter,1,1,REASON_COST|REASON_DISCARD,nil,tp)
end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then
        return (s.available(tp,s.thfilter) and s.available(tp,s.thfilter2)) or Duel.IsExistingMatchingCard(s.disfilter,tp,LOCATION_HAND,0,1,nil,tp)
    end
    local g=Duel.GetMatchingGroup(aux.NecroValleyFilter(function(c) return s.thfilter(c) or s.thfilter2(c) end),tp,LOCATION_DECK|LOCATION_GRAVE,0,nil)
    local loc=0
    if g:IsExists(Card.IsLocation,1,nil,LOCATION_DECK) then loc=loc|LOCATION_DECK end
    if g:IsExists(Card.IsLocation,1,nil,LOCATION_GRAVE) then loc=loc|LOCATION_GRAVE end
    Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,2,tp,loc)
end
function s.thop(e,tp,eg,ep,ev,re,r,rp)
    local a=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.thfilter),tp,LOCATION_DECK|LOCATION_GRAVE,0,nil)
    local b=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.thfilter2),tp,LOCATION_DECK|LOCATION_GRAVE,0,nil)
    if #a==0 or #b==0 then return end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
    local g=a:Select(tp,1,1,nil)
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
    g:Merge(b:Select(tp,1,1,nil))
    if Duel.SendtoHand(g,nil,REASON_EFFECT)>0 then Duel.ConfirmCards(1-tp,g:Filter(Card.IsLocation,nil,LOCATION_HAND)) end
end
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    return (Duel.GetAttacker()==c or Duel.GetAttackTarget()==c) and c:GetSequence()>4
end
function s.spfilter(c,e,tp)
	return c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and s.spfilter(chkc,e,tp) end
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and Duel.IsExistingTarget(aux.NecroValleyFilter(s.spfilter),tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local g=Duel.SelectTarget(tp,aux.NecroValleyFilter(s.spfilter),tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
	end
end
