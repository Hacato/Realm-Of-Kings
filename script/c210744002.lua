--ガーディアン・サモナー
--Guardian Summoner
--scripted by pyrQ
local s,id=GetID()
function s.initial_effect(c)
	--Equip
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(1068)
	e1:SetCategory(CATEGORY_EQUIP)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCost(s.eqcost)
	e1:SetTarget(s.eqtg)
	e1:SetOperation(s.eqop)
	c:RegisterEffect(e1)
	--Special Summon and Equip
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(2)
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_EQUIP)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCondition(aux.NOT(s.quickcon))
	e2:SetTarget(s.sptg)
	e2:SetOperation(s.spop)
	c:RegisterEffect(e2)
	--become Quick
	local e3=e2:Clone()
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_FREE_CHAIN)
	e3:SetCondition(s.quickcon)
	c:RegisterEffect(e3)
    -- Reverse negative additive Equip modifiers. Only the lowest-field-ID
    -- applicable Summoner compensates per target and stat.
    for _,code in ipairs({EFFECT_UPDATE_ATTACK,EFFECT_UPDATE_DEFENSE}) do
        local e4=Effect.CreateEffect(c)
        e4:SetType(EFFECT_TYPE_FIELD)
        e4:SetCode(code)
        e4:SetRange(LOCATION_MZONE)
        e4:SetTargetRange(LOCATION_MZONE,LOCATION_MZONE)
        e4:SetTarget(function(_,tc) return tc:IsFaceup() and tc:IsSetCard(0x52) end)
        e4:SetValue(s.revvalue)
        e4:SetLabel(id)
        c:RegisterEffect(e4)
    end
end
s.listed_series={0x52}
function s.eqcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsDiscardable,tp,LOCATION_HAND,0,1,nil) end
	Duel.DiscardHand(tp,Card.IsDiscardable,1,1,REASON_COST+REASON_DISCARD,nil)
end
function s.eqfilter(c,ec)
	return c:IsType(TYPE_SPELL) and c:IsType(TYPE_EQUIP) and c:CheckEquipTarget(ec)
end
function s.eqtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.eqfilter),tp,LOCATION_DECK+LOCATION_GRAVE,0,1,nil,e:GetHandler()) end
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,nil,1,tp,LOCATION_DECK+LOCATION_GRAVE)
end
function s.eqop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 or c:IsFacedown() or not c:IsRelateToEffect(e) then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.eqfilter),tp,LOCATION_DECK+LOCATION_GRAVE,0,1,1,nil,c)
	local tc=g:GetFirst()
	if tc then
		Duel.Equip(tp,tc,c)
	end
end
function s.tgfilter(c,e,tp,tc)
    return c:IsType(TYPE_EQUIP) and c:IsFaceup() and c:GetEquipTarget()==tc
        and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.spfilter),tp,LOCATION_HAND|LOCATION_DECK|LOCATION_GRAVE,0,1,nil,e,tp,c)
end
function s.spfilter(c,e,tp,eq)
    if not c:IsMonster() or not c:IsSetCard(0x52) or not c:IsCanBeSpecialSummoned(e,0,tp,false,false)
        or not eq:CheckEquipTarget(c) then return false end
    for _,code in ipairs({eq:GetCode()}) do
        if c:ListsCode(code) then return true end
    end
    return false
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and Duel.IsExistingTarget(s.tgfilter,tp,LOCATION_SZONE,0,1,nil,e,tp,e:GetHandler()) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)
	Duel.SelectTarget(tp,s.tgfilter,tp,LOCATION_SZONE,0,1,1,nil,e,tp,e:GetHandler())
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,0,LOCATION_HAND+LOCATION_DECK+LOCATION_GRAVE)
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,nil,1,tp,LOCATION_SZONE)
end
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local tc=Duel.GetFirstTarget()
	if not tc or not tc:IsRelateToEffect(e) or not tc:IsFaceup() or not tc:IsControler(tp)
        or tc:GetEquipTarget()~=e:GetHandler() or Duel.GetLocationCount(tp,LOCATION_MZONE)<1 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.spfilter),tp,LOCATION_HAND|LOCATION_DECK|LOCATION_GRAVE,0,1,1,nil,e,tp,tc)
	if #g>0 and Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)>0 then
		local sc=g:GetFirst()
        if tc:IsFaceup() and tc:IsRelateToEffect(e) and sc:IsFaceup() and tc:CheckEquipTarget(sc) then Duel.Equip(tp,tc,sc) end
		--cannot Special Summon from the Extra Deck
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_FIELD)
		e1:SetRange(LOCATION_MZONE)
		e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
		e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
		e1:SetAbsoluteRange(tp,1,0)
		e1:SetTarget(s.splimit)
		e1:SetReset(RESET_EVENT|RESETS_STANDARD)
        e1:SetCondition(function(e) return e:GetHandler():IsFaceup() end)
		g:GetFirst():RegisterEffect(e1,true)
	end
end
function s.splimit(e,c)
	return c:IsLocation(LOCATION_EXTRA)
end
function s.quickcon(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    return c:GetEquipGroup():IsExists(function(ec)
        return ec:IsFaceup() and not ec:IsDisabled() and ec:IsCode(210744007) and ec:GetEquipTarget()==c
    end,1,nil)
end
function s.is_source(eff,tc)
    local h,o=eff:GetHandler(),eff:GetOwner()
    local function linked(ec)
        return ec and ec:IsFaceup() and not ec:IsDisabled() and ec:GetEquipTarget()==tc
    end
    return linked(h) or linked(o)
end
function s.revvalue(e,tc)
    local vals={tc:IsHasEffect(e:GetCode())}
    local selfid=e:GetHandler():GetFieldID()
    for _,eff in ipairs(vals) do
        if eff and eff~=e and eff:GetLabel()==id and eff:GetValue()==s.revvalue
            and eff:GetHandler():GetFieldID()<selfid then
            return 0
        end
    end
    local add=0
    for _,eff in ipairs(vals) do
        if eff and s.is_source(eff,tc) then
            local v=eff:GetValue()
            if type(v)=='function' then v=v(eff,tc) end
            if type(v)=='number' and v<0 then add=add-2*v end
        end
    end
    return add
end
