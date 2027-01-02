--March of the Roids
local s,id=GetID()
function s.initial_effect(c)
	--Activate
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
    --Special Summon
	local e2=Effect.CreateEffect(c)
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_TO_GRAVE)
	e2:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_DAMAGE_STEP)
	e2:SetCountLimit(1,{id,1})
	e2:SetCondition(s.spcon)
	e2:SetTarget(s.sptg2)
	e2:SetOperation(s.spop2)
	c:RegisterEffect(e2)
end
s.listed_series={0x16}
function s.spfilter(c,e,tp)
	return c:IsSetCard(0x16) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
            and (c:IsLocation(LOCATION_HAND+LOCATION_GRAVE) or (c:IsLocation(LOCATION_DECK) and not Duel.IsExistingMatchingCard(function(tc) return tc:IsFaceup() and tc:IsSetCard(0x16) and tc:IsAttribute(c:GetAttribute()) end,tp,LOCATION_MZONE,0,1,nil)))
end
function s.selchk(tp)
	return Duel.IsExistingMatchingCard(aux.FaceupFilter(Card.IsSetCard,0x16),tp,LOCATION_MZONE,0,1,nil)
end
function s.locations(e,tp)
 local loc=0
 for _,zone in ipairs({LOCATION_HAND,LOCATION_GRAVE}) do
  if Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.spfilter),tp,zone,0,1,nil,e,tp) then loc=loc|zone end
 end
 if s.selchk(tp) and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_DECK,0,1,nil,e,tp) then
  loc=loc|LOCATION_DECK
 end
 return loc
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
 local loc=s.locations(e,tp)
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and loc~=0 end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,loc)
end
function s.spop(e,tp,eg,ep,ev,re,r,rp)
 if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
 local loc=s.locations(e,tp)
 if loc==0 then return end
 if (loc&LOCATION_DECK)~=0 and (loc&(LOCATION_HAND|LOCATION_GRAVE))~=0 then
  loc=Duel.SelectYesNo(tp,aux.Stringid(id,0)) and LOCATION_DECK or loc&(LOCATION_HAND|LOCATION_GRAVE)
 end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.spfilter),tp,loc,0,1,1,nil,e,tp)
 if #g>0 then Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP) end
end
--[Special Summon]
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	return re and rp==tp and re:GetHandler():IsSetCard(0x16) and (e:GetHandler():IsReason(REASON_COST) or e:GetHandler():IsReason(REASON_EFFECT))
end
function s.filter(c,e,tp)
	return c:IsRace(RACE_MACHINE) and c:HasLevel() and c:IsLevelBelow(4) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.sptg2(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and Duel.IsExistingMatchingCard(s.filter,tp,LOCATION_DECK,0,1,nil,e,tp) end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
end
function s.spop2(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local g=Duel.SelectMatchingCard(tp,s.filter,tp,LOCATION_DECK,0,1,1,nil,e,tp)
	if #g>0 then
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end