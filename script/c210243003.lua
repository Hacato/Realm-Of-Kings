--Venom Channeler
local s,id=GetID()
Duel.LoadScript("venom-archive.lua")
function s.initial_effect(c)
	--Effects of "Venom" monsters become quick
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetCode(id)
	e1:SetRange(LOCATION_MZONE)
	e1:SetTargetRange(1,0)
	c:RegisterEffect(e1)
    -- Scoped native grants for the only stock Venom monsters with ignition effects.
    local e1a=Effect.CreateEffect(c)
    e1a:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
    e1a:SetCode(EVENT_ADJUST)
    e1a:SetRange(LOCATION_MZONE)
    e1a:SetOperation(s.adjust)
    c:RegisterEffect(e1a)
    --Special summon itself
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_HAND+LOCATION_GRAVE)
	e2:SetCountLimit(1,id)
	e2:SetCost(s.spcost)
	e2:SetTarget(s.sptg)
	e2:SetOperation(s.spop)
	c:RegisterEffect(e2)
    --Special summon a "Venom" from hand or GY
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
	e3:SetCountLimit(1,{id,1})
	e3:SetCode(EVENT_SUMMON_SUCCESS)
	e3:SetTarget(s.sptg2)
	e3:SetOperation(s.spop2)
	c:RegisterEffect(e3)
	local e4=e3:Clone()
	e4:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e4)
end
s.listed_series={0x50}
s.counter_list={COUNTER_VENOM}
function s.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsCanRemoveCounter(tp,1,1,COUNTER_VENOM,1,REASON_COST) end
	Duel.RemoveCounter(tp,1,1,COUNTER_VENOM,1,REASON_COST)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then
        Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
    end
end
function s.spfilter(c,e,tp)
	return c:IsSetCard(0x50) and c:IsMonster() and not c:IsCode(id) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP)
end
function s.sptg2(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.spfilter),tp,LOCATION_GRAVE+LOCATION_HAND,0,1,nil,e,tp) end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE+LOCATION_HAND)
end
function s.spop2(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.spfilter),tp,LOCATION_GRAVE+LOCATION_HAND,0,1,1,nil,e,tp)
	if #g>0 then
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end
function s.adjust(e,tp,eg,ep,ev,re,r,rp)
    local g=Duel.GetMatchingGroup(function(c)
        return c:IsFaceup() and c:IsSetCard(SET_VENOM) and c:IsOriginalCode(9284723,36278828,73899015) and c:GetFlagEffect(id)==0
    end,tp,LOCATION_MZONE,0,nil)
    for tc in aux.Next(g) do
        for _,oe in ipairs({tc:GetOwnEffects()}) do
            if oe:IsHasType(EFFECT_TYPE_IGNITION) and oe:GetRange()&LOCATION_MZONE~=0 then
                local qe=oe:Clone()
                local cond,cost=oe:GetCondition(),oe:GetCost()
                qe:SetType(EFFECT_TYPE_QUICK_O)
                qe:SetCode(EVENT_FREE_CHAIN)
                qe:SetHintTiming(0,TIMINGS_CHECK_MONSTER_E)
                qe:SetCountLimit(1)
                qe:SetCondition(function(e,tp,eg,ep,ev,re,r,rp)
                    return e:GetHandler():IsSetCard(SET_VENOM) and Duel.IsPlayerAffectedByEffect(tp,id)
                        and oe:CheckCountLimit(tp) and (not cond or cond(e,tp,eg,ep,ev,re,r,rp))
                end)
                qe:SetCost(function(e,tp,eg,ep,ev,re,r,rp,chk)
                    if chk==0 then return oe:CheckCountLimit(tp) and (not cost or cost(e,tp,eg,ep,ev,re,r,rp,0)) end
                    oe:UseCountLimit(tp)
                    if cost then cost(e,tp,eg,ep,ev,re,r,rp,1) end
                end)
                qe:SetReset(RESET_EVENT|RESETS_STANDARD)
                tc:RegisterEffect(qe)
            end
        end
        tc:RegisterFlagEffect(id,RESET_EVENT|RESETS_STANDARD,0,1)
    end
end
