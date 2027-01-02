--R-Genex Controller
local s,id=GetID()
function s.initial_effect(c)
    --link summon
    c:EnableReviveLimit()
    Link.AddProcedure(c,nil,2,2,s.lcheck)
    --Search
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.thcon)
	e1:SetTarget(s.thtg)
	e1:SetOperation(s.thop)
	c:RegisterEffect(e1)
    --Additional Summons
    local e2=Effect.CreateEffect(c)
    e2:SetCategory(CATEGORY_SUMMON)
    e2:SetType(EFFECT_TYPE_IGNITION)
    e2:SetRange(LOCATION_MZONE)
    e2:SetCost(s.nscost)
    e2:SetTarget(s.nstg)
    e2:SetOperation(s.nsop)
    c:RegisterEffect(e2)
end
s.listed_names={68505803}
s.listed_series={SET_GENEX}
function s.lcheck(g,lc,tp)
	return g:IsExists(Card.IsCode,1,nil,68505803)
end
function s.thfilter(c)
	return c:IsSetCard(SET_GENEX) and c:IsAbleToHand()
end
function s.thcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_LINK)
end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
	if #g>0 then
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,g)
	end
end
--Additional Summons
function s.usedattrs(tp)
 local mask=0
 for _,v in ipairs({Duel.GetFlagEffectLabel(tp,id)}) do mask=mask|v end
 return mask
end
function s.costfilter(c,tp)
 return c:IsMonster() and c:IsAbleToGraveAsCost() and Duel.IsExistingMatchingCard(s.nsfilter,tp,LOCATION_HAND,0,1,nil,c:GetAttribute(),tp)
end
function s.nsfilter(c,att,tp)
 return c:IsMonster() and c:IsSetCard(SET_GENEX) and c:IsAttribute(att) and (c:GetOriginalAttribute()&s.usedattrs(tp))==0 and c:IsSummonable(true,nil)
end
function s.nscost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.costfilter,tp,LOCATION_DECK,0,1,nil,tp) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
 local tc=Duel.SelectMatchingCard(tp,s.costfilter,tp,LOCATION_DECK,0,1,1,nil,tp):GetFirst()
 e:SetLabel(tc:GetAttribute())
 Duel.SendtoGrave(tc,REASON_COST)
end
function s.nstg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
 Duel.SetOperationInfo(0,CATEGORY_SUMMON,nil,1,tp,LOCATION_HAND)
end
function s.nsop(e,tp,eg,ep,ev,re,r,rp)
 local att=e:GetLabel()
 local c=e:GetHandler()
 local e1=Effect.CreateEffect(c)
 e1:SetDescription(aux.Stringid(id,0))
 e1:SetType(EFFECT_TYPE_FIELD)
 e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
 e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_CLIENT_HINT)
 e1:SetTargetRange(1,0)
 e1:SetTarget(s.splimit)
 e1:SetReset(RESET_PHASE+PHASE_END)
 Duel.RegisterEffect(e1,tp)
 aux.addTempLizardCheck(c,tp,s.lizfilter)
 local g=Duel.GetMatchingGroup(s.nsfilter,tp,LOCATION_HAND,0,nil,att,tp)
 if #g==0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SUMMON)
 local tc=g:Select(tp,1,1,nil):GetFirst()
 Duel.RegisterFlagEffect(tp,id,RESET_PHASE+PHASE_END,0,1,tc:GetOriginalAttribute())
 Duel.Summon(tp,tc,true,nil)
end
function s.splimit(e,c)
	return not c:IsType(TYPE_SYNCHRO) and c:IsLocation(LOCATION_EXTRA)
end
function s.lizfilter(e,c)
	return not c:IsOriginalType(TYPE_SYNCHRO)
end
