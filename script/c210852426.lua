--Red-Eyes Darkness Metal Plus Dragon
local s,id=GetID()
function s.initial_effect(c)
	--Link summon
	Link.AddProcedure(c,aux.FilterBoolFunctionEx(Card.IsSetCard,0x3b),2)
	c:EnableReviveLimit()
    --Special summon
    local e0=Effect.CreateEffect(c)
    e0:SetType(EFFECT_TYPE_FIELD)
    e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
    e0:SetCode(EFFECT_SPSUMMON_PROC)
    e0:SetRange(LOCATION_EXTRA)
    e0:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
    e0:SetCondition(s.spcon)
    e0:SetTarget(s.sptg)
    e0:SetValue(SUMMON_TYPE_LINK)
    c:RegisterEffect(e0)
    --ATK Boost
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetCode(EFFECT_UPDATE_ATTACK)
	e1:SetRange(LOCATION_MZONE)
	e1:SetValue(s.val)
	c:RegisterEffect(e1)
    --Immune
    local e2=Effect.CreateEffect(c)
    e2:SetType(EFFECT_TYPE_SINGLE)
    e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
    e2:SetRange(LOCATION_MZONE)
    e2:SetCode(EFFECT_IMMUNE_EFFECT)
    e2:SetValue(s.efilter)
    c:RegisterEffect(e2)
    --Negate Spell/Trap or effect
	local e3=Effect.CreateEffect(c)
	e3:SetCategory(CATEGORY_DISABLE+CATEGORY_DESTROY)
	e3:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_CHAINING)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1)
	e3:SetCondition(s.discon)
    e3:SetCost(s.discost)
	e3:SetTarget(s.distg)
	e3:SetOperation(s.disop)
	c:RegisterEffect(e3)
end
s.listed_series={0x3b}
function s.lkfilter(c,lc,tp)
    return c:IsFaceup() and (c:IsLevelAbove(7) or c:IsRankAbove(7)) and c:IsSetCard(SET_RED_EYES)
      and c:IsRace(RACE_DRAGON) and c:GetEquipCount()>0 and c:IsCanBeLinkMaterial(lc,tp)
      and c:IsAbleToGraveAsCost() and Duel.GetLocationCountFromEx(tp,tp,c,lc)>0
end
function s.getgroup(lc,tp,must)
    local g=Duel.GetMatchingGroup(s.lkfilter,tp,LOCATION_MZONE,0,nil,lc,tp)
    local mg=Auxiliary.GetMustBeMaterialGroup(tp,g,tp,lc,g,REASON_LINK)
    if must then mg:Merge(must) end
    if #mg>1 then return Group.CreateGroup() end
    if #mg==1 then return g:Filter(function(c) return mg:IsContains(c) end,nil) end
    return g
end
function s.spcon(e,c,must,g,min,max)
    if c==nil then return true end
    return #s.getgroup(c,c:GetControler(),must)>0 and (not min or min<=1)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk,c,must,g,min,max)
    local rg=s.getgroup(c,tp,must)
    if #rg==0 or (min and min>1) then return false end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
    local sg=rg:Select(tp,1,1,nil)
    local tc=sg:GetFirst()
    c:SetMaterial(sg)
    return Duel.SendtoGrave(sg,REASON_MATERIAL|REASON_LINK)>0 and tc:IsLocation(LOCATION_GRAVE)
end
function s.val(e,c)
	return Duel.GetMatchingGroupCount(Card.IsRace,c:GetControler(),LOCATION_GRAVE,0,nil,RACE_DRAGON)*400
end
function s.efilter(e,re)
	return e:GetHandlerPlayer()~=re:GetHandlerPlayer() and re:IsSpellTrapEffect()
end
function s.discon(e,tp,eg,ep,ev,re,r,rp)
	if e:GetHandler():IsStatus(STATUS_BATTLE_DESTROYED) then return false end
	return re:IsSpellTrapEffect() and Duel.IsChainDisablable(ev)
end
function s.discost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsDiscardable,tp,LOCATION_HAND,0,1,nil) end
	Duel.DiscardHand(tp,Card.IsDiscardable,1,1,REASON_DISCARD+REASON_COST)
end
function s.distg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,eg,1,0,0)
	if re:GetHandler():IsDestructable() and re:GetHandler():IsRelateToEffect(re) then
		Duel.SetOperationInfo(0,CATEGORY_DESTROY,eg,1,0,0)
	end
end
function s.spfilter(c,e,tp,zone)
	return c:IsRace(RACE_DRAGON) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP,tp,zone)
end
function s.disop(e,tp,eg,ep,ev,re,r,rp)
    if not Duel.NegateEffect(ev) then return end
    local tc=re:GetHandler()
    if not tc:IsRelateToEffect(re) or Duel.Destroy(tc,REASON_EFFECT)==0 then return end
    local c=e:GetHandler()
    if not c:IsRelateToEffect(e) or not c:IsFaceup() then return end
    local zone=c:GetLinkedZone(tp)
    if zone~=0 and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.spfilter),tp,LOCATION_GRAVE,0,1,nil,e,tp,zone)
      and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then
        Duel.BreakEffect()
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
        local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.spfilter),tp,LOCATION_GRAVE,0,1,1,nil,e,tp,zone)
        Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP,zone)
    end
end
