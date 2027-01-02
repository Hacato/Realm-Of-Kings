--Madoka Kaname
--updated by MasterQuest
local COUNTER_GRIEF=0x1900
local s,id=GetID()
function s.initial_effect(c)
	c:EnableCounterPermit(COUNTER_GRIEF,LOCATION_PZONE)
	c:SetCounterLimit(COUNTER_GRIEF,3)
	--pendulum summon
	Pendulum.AddProcedure(c)
	--increase pendulum scale
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_PZONE)
	e1:SetCountLimit(1)
	e1:SetTarget(s.ipstg)
	e1:SetOperation(s.ipsop)
	c:RegisterEffect(e1)
	--place grief counter
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_CONTINUOUS+EFFECT_TYPE_FIELD)
		e2:SetCode(EVENT_CHAINING)
	e2:SetRange(LOCATION_PZONE)
	e2:SetOperation(s.markop)
	c:RegisterEffect(e2)
    local bad=e2:Clone()
    bad:SetCode(EVENT_CHAIN_DISABLED)
    bad:SetOperation(s.badop)
    c:RegisterEffect(bad)
    local bad2=bad:Clone()
    bad2:SetCode(EVENT_CHAIN_NEGATED)
    c:RegisterEffect(bad2)
    local e3=Effect.CreateEffect(c)
    e3:SetType(EFFECT_TYPE_CONTINUOUS|EFFECT_TYPE_FIELD)
    e3:SetCode(EVENT_CHAIN_SOLVED)
    e3:SetRange(LOCATION_PZONE)
    e3:SetOperation(s.acop)
    c:RegisterEffect(e3)
	--special summon
	local e4=Effect.CreateEffect(c)
	e4:SetCategory(CATEGORY_DESTROY+CATEGORY_SPECIAL_SUMMON)
	e4:SetDescription(aux.Stringid(id,1))
	e4:SetType(EFFECT_TYPE_IGNITION)
	e4:SetRange(LOCATION_PZONE)
	e4:SetCondition(s.sscon)
	e4:SetTarget(s.sstg)
	e4:SetOperation(s.ssop)
	c:RegisterEffect(e4)
end
s.counter_place_list={COUNTER_GRIEF}
s.listed_names={210633308} --Ultimate Madoka
-- 0xf72 = Puella Magi
function s.hasidx(c,flag,ev)
    for _,n in ipairs({c:GetFlagEffectLabel(flag)}) do
        if n==ev then return true end
    end
    return false
end
function s.markop(e,tp,eg,ep,ev,re,r,rp)
    if re and re:GetHandler():IsSetCard(0xf72) and re:GetOperation() then
        e:GetHandler():RegisterFlagEffect(id,RESET_EVENT|RESETS_STANDARD|RESET_CHAIN,0,1,ev)
    end
end
function s.badop(e,tp,eg,ep,ev,re,r,rp)
    e:GetHandler():RegisterFlagEffect(id+1,RESET_EVENT|RESETS_STANDARD|RESET_CHAIN,0,1,ev)
end
function s.acop(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    if c:GetFlagEffect(id+2)==0 and c:IsCanAddCounter(COUNTER_GRIEF,1)
        and s.hasidx(c,id,ev) and not s.hasidx(c,id+1,ev)
        and not Duel.GetChainInfo(ev,CHAININFO_DISABLE_REASON) then
        if c:AddCounter(COUNTER_GRIEF,1) then
            c:RegisterFlagEffect(id+2,RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END,0,1)
        end
    end
end
function s.ipstg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
end
function s.ipsop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_UPDATE_LSCALE)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
	e1:SetValue(c:GetLeftScale())
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EFFECT_UPDATE_RSCALE)
	e2:SetValue(c:GetRightScale())
	c:RegisterEffect(e2)
end
function s.sscon(e,tp)
	return e:GetHandler():GetCounter(COUNTER_GRIEF) >= 3
end
function s.ssfilter(c,e,tp)
	-- Ultimate Madoka
	return c:IsCode(210633308) and Duel.GetLocationCountFromEx(tp,tp,nil,c)>0 and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.sstg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsDestructable() and Duel.IsExistingMatchingCard(s.ssfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp) end
    Duel.SetOperationInfo(0,CATEGORY_DESTROY,e:GetHandler(),1,tp,LOCATION_PZONE)
    Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
function s.ssop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- Destroy self
	if c:IsRelateToEffect(e) and Duel.Destroy(c,REASON_EFFECT)>0 then
		-- Special Summon Ultimate Madoka
		if Duel.GetLocationCountFromEx(tp)<=0 or not Duel.IsExistingMatchingCard(s.ssfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp) then return end
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
		local tc=Duel.SelectMatchingCard(tp,s.ssfilter,tp,LOCATION_EXTRA,0,1,1,nil,e,tp):GetFirst()
		if tc and Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)>0 then tc:CompleteProcedure() end
	end
end
