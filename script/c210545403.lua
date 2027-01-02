--Protector Priest Shimon
local s,id=GetID()
function s.initial_effect(c)
    c:EnableReviveLimit()
    --Fusion materials
    Fusion.AddProcMix(c,false,true,aux.FilterBoolFunctionEx(Card.IsRace,RACE_SPELLCASTER),aux.FilterBoolFunction(Card.IsAttackBelow,1000))
    --Special summon
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_UNCOPYABLE)
	e1:SetCode(EFFECT_SPSUMMON_PROC)
	e1:SetRange(LOCATION_EXTRA)
	e1:SetCondition(s.spcon)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
    --Set
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DELAY)
    e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetCondition(function(e) return e:GetHandler():IsPreviousLocation(LOCATION_EXTRA) end)
	e2:SetCost(s.setcost)
 e2:SetTarget(s.settg)
	e2:SetOperation(s.setop)
	c:RegisterEffect(e2)
	--Synchro summon
	local e3=Effect.CreateEffect(c)
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1,{id,1})
	e3:SetTarget(s.syntg)
	e3:SetOperation(s.synop)
	c:RegisterEffect(e3)
end
s.listed_names={64043465}
s.listed_series={SET_FORBIDDEN_ONE}
--Special summon
function s.spfilter(c,tp,sc)
	return c:IsMonster() and c:IsSetCard(SET_FORBIDDEN_ONE) and Duel.GetLocationCountFromEx(tp,tp,c,sc)>0
end
function s.spcon(e,c)
 if c==nil then return true end
 local tp=c:GetControler()
 return Duel.CheckReleaseGroupCost(tp,s.spfilter,1,false,nil,nil,tp,c)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk,c)
 local g=Duel.SelectReleaseGroupCost(tp,s.spfilter,1,1,false,nil,nil,tp,c)
 if #g>0 then g:KeepAlive() e:SetLabelObject(g) return true end
 return false
end
function s.spop(e,tp,eg,ep,ev,re,r,rp,c)
	local g=e:GetLabelObject()
	if not g then return end
	Duel.Release(g,REASON_COST+REASON_MATERIAL)
	g:DeleteGroup()
end
--Set
function s.cfilter(c,tp)
 return c:IsMonster() and c:IsSetCard(SET_FORBIDDEN_ONE) and c:IsAbleToGraveAsCost()
end
function s.filter(c)
	return c:IsCode(64043465) and c:IsSSetable()
end
function s.setcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_HAND+LOCATION_DECK,0,1,nil,tp) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
	local g=Duel.SelectMatchingCard(tp,s.cfilter,tp,LOCATION_HAND+LOCATION_DECK,0,1,1,nil,tp)
	Duel.SendtoGrave(g,REASON_COST)
end
function s.settg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0 and Duel.IsExistingMatchingCard(s.filter,tp,LOCATION_DECK,0,1,nil) end
end
function s.setop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)
	local g=Duel.SelectMatchingCard(tp,s.filter,tp,LOCATION_DECK,0,1,1,nil)
	if #g>0 then
		Duel.SSet(tp,g:GetFirst())
	end
end
--Synchro summon
function s.fieldfilter(c)
 return c:IsMonster() and c:HasLevel() and c:GetOriginalLevel()>0 and c:IsAbleToGrave()
end
function s.deckfilter(c)
 return c:IsMonster() and c:IsSetCard(SET_FORBIDDEN_ONE) and c:GetOriginalLevel()>0 and c:IsAbleToGrave()
end
function s.finalcheck(sg,e,tp,mg,sc,sh)
 return sg:IsContains(sh) and sg:FilterCount(Card.IsLocation,nil,LOCATION_DECK)==1
  and sg:GetSum(Card.GetOriginalLevel)==sc:GetLevel()
  and Duel.GetLocationCountFromEx(tp,tp,sg:Filter(Card.IsLocation,nil,LOCATION_MZONE),sc)>0
end
function s.matgroup(e,tp)
 return Duel.GetMatchingGroup(s.fieldfilter,tp,LOCATION_MZONE,0,nil)+Duel.GetMatchingGroup(s.deckfilter,tp,LOCATION_DECK,0,nil)
end
function s.synfilter(sc,e,tp,mg,sh)
 return sc:IsType(TYPE_SYNCHRO) and sc:IsCanBeSpecialSummoned(e,SUMMON_TYPE_SYNCHRO,tp,false,false)
 and aux.SelectUnselectGroup(mg,e,tp,2,#mg,function(sg,e,tp,mg) return s.finalcheck(sg,e,tp,mg,sc,sh) end,0)
end
function s.syntg(e,tp,eg,ep,ev,re,r,rp,chk)
 local c=e:GetHandler()
 local mg=s.matgroup(e,tp)
 if chk==0 then return s.fieldfilter(c) and Duel.IsExistingMatchingCard(s.synfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp,mg,c) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
 Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,2,tp,LOCATION_DECK|LOCATION_MZONE)
end
function s.synop(e,tp,eg,ep,ev,re,r,rp)
 local c=e:GetHandler()
 if not c:IsRelateToEffect(e) or not c:IsFaceup() or not s.fieldfilter(c) then return end
 local mg=s.matgroup(e,tp)
 local g=Duel.GetMatchingGroup(s.synfilter,tp,LOCATION_EXTRA,0,nil,e,tp,mg,c)
 if #g==0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local sc=g:Select(tp,1,1,nil):GetFirst()
 local check=function(sg,e,tp,mg) return s.finalcheck(sg,e,tp,mg,sc,c) end
 local sg=aux.SelectUnselectGroup(mg,e,tp,2,#mg,check,1,tp,HINTMSG_TOGRAVE,check)
 if #sg>0 and check(sg,e,tp,mg) and Duel.SendtoGrave(sg,REASON_EFFECT)==#sg and sg:FilterCount(Card.IsLocation,nil,LOCATION_GRAVE)==#sg then
  if Duel.SpecialSummon(sc,SUMMON_TYPE_SYNCHRO,tp,tp,false,false,POS_FACEUP)>0 then sc:CompleteProcedure() end
 end
end
