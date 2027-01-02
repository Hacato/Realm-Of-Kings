--Muffet the Underground Merchant
local COUNTER_LV=0x1950
local s,id=GetID()
function s.initial_effect(c)
	--Special Summon itself
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_SPSUMMON_PROC)
	e1:SetProperty(EFFECT_FLAG_UNCOPYABLE)
	e1:SetRange(LOCATION_HAND)
	e1:SetCondition(s.spcon)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
    --Special Summon token
	local e2=Effect.CreateEffect(c)
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TOKEN)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1)
	e2:SetCondition(s.tkcon)
	e2:SetCost(s.tkcost)
	e2:SetTarget(s.tktg)
	e2:SetOperation(s.tkop)
	c:RegisterEffect(e2)
    --Counter
	local e3=Effect.CreateEffect(c)
	e3:SetCategory(CATEGORY_COUNTER)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
    e3:SetCode(EVENT_BE_BATTLE_TARGET)
    e3:SetCondition(s.ctcon)
	e3:SetTarget(s.cttg)
	e3:SetOperation(s.ctop)
	c:RegisterEffect(e3)
    --Destroy replace
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e4:SetProperty(EFFECT_FLAG_SINGLE_RANGE+EFFECT_FLAG_NO_TURN_RESET)
	e4:SetCode(EFFECT_DESTROY_REPLACE)
	e4:SetRange(LOCATION_MZONE)
	e4:SetTarget(s.reptg)
	c:RegisterEffect(e4)
end
s.counter_place_list={COUNTER_LV}
s.listed_names={210144001,210144077}
s.listed_series={0x0f4a}
function s.spcon(e,c)
    if c==nil then return true end
    local tp=c:GetControler()
    local half=math.floor(Duel.GetLP(tp)/2)
    local cost=Duel.IsExistingMatchingCard(aux.FaceupFilter(Card.IsCode,210144001),tp,LOCATION_MZONE,0,1,nil)
    return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and (Duel.CheckLPCost(tp,half) or (cost and Duel.CheckLPCost(tp,1000)))
end
function s.spop(e,tp,eg,ep,ev,re,r,rp,c)
    local half=math.floor(Duel.GetLP(tp)/2)
    local alt=Duel.CheckLPCost(tp,1000) and Duel.IsExistingMatchingCard(aux.FaceupFilter(Card.IsCode,210144001),tp,LOCATION_MZONE,0,1,nil)
    if alt and (not Duel.CheckLPCost(tp,half) or Duel.SelectYesNo(tp,aux.Stringid(id,0))) then Duel.PayLPCost(tp,1000)
    else Duel.PayLPCost(tp,half) end
end
function s.tkcon(e,tp,eg,ep,ev,re,r,rp)
	local ph=Duel.GetCurrentPhase()
	return ph>PHASE_MAIN1 and ph<PHASE_MAIN2
end
function s.legalpay(tp)
    local t={}
    for n=100,2500,100 do
        if Duel.CheckLPCost(tp,n) and Duel.IsPlayerCanSpecialSummonMonster(tp,210144077,0x0f4a,TYPES_TOKEN,n,0,6,RACE_INSECT,ATTRIBUTE_DARK) then t[#t+1]=n end
    end
    return t
end
function s.tkcost(e,tp,eg,ep,ev,re,r,rp,chk)
    local t=s.legalpay(tp)
    if chk==0 then return #t>0 end
    local ac=Duel.AnnounceNumber(tp,table.unpack(t))
    Duel.PayLPCost(tp,ac)
    e:SetLabel(ac)
end
function s.tktg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 end
    Duel.SetOperationInfo(0,CATEGORY_TOKEN,nil,1,0,0)
    Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,0)
end
function s.tkop(e,tp,eg,ep,ev,re,r,rp)
    if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0
        or not Duel.IsPlayerCanSpecialSummonMonster(tp,210144077,0x0f4a,TYPES_TOKEN,e:GetLabel(),0,6,RACE_INSECT,ATTRIBUTE_DARK) then return end
    local token=Duel.CreateToken(tp,210144077)
    if Duel.SpecialSummonStep(token,0,tp,tp,false,false,POS_FACEUP) then
        local e1=Effect.CreateEffect(e:GetHandler())
        e1:SetType(EFFECT_TYPE_SINGLE)
        e1:SetCode(EFFECT_SET_ATTACK)
        e1:SetValue(e:GetLabel())
        e1:SetReset(RESET_EVENT|RESETS_STANDARD)
        token:RegisterEffect(e1)
    end
    Duel.SpecialSummonComplete()
end
function s.ctcon(e,tp,eg,ep,ev,re,r,rp)
    local at=Duel.GetAttacker()
    return at and at:IsCode(210144001)
end
function s.cttg(e,tp,eg,ep,ev,re,r,rp,chk)
    local at=Duel.GetAttacker()
    if chk==0 then return at and at:IsFaceup() and at:IsRelateToBattle() end
end
function s.ctop(e,tp,eg,ep,ev,re,r,rp)
    local at=Duel.GetAttacker()
    if not at or not at:IsFaceup() or not at:IsLocation(LOCATION_MZONE) or not at:IsRelateToBattle() then return end
    local n=math.min(7,19-at:GetCounter(COUNTER_LV))
    while n>0 and not at:IsCanAddCounter(COUNTER_LV,n) do n=n-1 end
    if n>0 then Duel.Hint(HINT_CARD,tp,id) at:AddCounter(COUNTER_LV,n) end
end

function s.reptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsFaceup() and not c:IsHasEffect(EFFECT_REVERSE_UPDATE) and not c:IsReason(REASON_REPLACE) and (c:IsReason(REASON_EFFECT) or c:IsReason(REASON_BATTLE))
		and c:GetDefense()>=500 end
	if Duel.SelectEffectYesNo(tp,c,96) then
        local olddef=c:GetDefense()
        local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_DEFENSE)
		e1:SetValue(-500)
        e1:SetReset(RESET_EVENT|RESETS_STANDARD_DISABLE)
		c:RegisterEffect(e1)
        if c:GetDefense()~=olddef-500 then e1:Reset() return false end
		return true
	else return false end
end