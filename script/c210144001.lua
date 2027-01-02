--Frisk the Human
local COUNTER_LV=0x1950
local s,id=GetID()
function s.initial_effect(c)
    c:EnableCounterPermit(COUNTER_LV)
	c:SetCounterLimit(COUNTER_LV,19)
	--Special summon itself from GY
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_GRAVE)
	e1:SetTarget(s.target)
	e1:SetOperation(s.operation)
	c:RegisterEffect(e1)
    --Cannot be Tributed
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCode(EFFECT_UNRELEASABLE_SUM)
	e2:SetValue(1)
	c:RegisterEffect(e2)
	local e3=e2:Clone()
	e3:SetCode(EFFECT_UNRELEASABLE_NONSUM)
	c:RegisterEffect(e3)
    --Special Summon limit
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_FIELD)
	e4:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e4:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e4:SetRange(LOCATION_MZONE)
	e4:SetTargetRange(1,0)
	e4:SetTarget(s.splimit)
	c:RegisterEffect(e4)
    --Immune
	local e5=Effect.CreateEffect(c)
	e5:SetType(EFFECT_TYPE_SINGLE)
    e5:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e5:SetCode(EFFECT_IMMUNE_EFFECT)
    e5:SetRange(LOCATION_MZONE)
	e5:SetValue(s.immval)
	c:RegisterEffect(e5)
    --Self attack
    local e6=Effect.CreateEffect(c)
    e6:SetType(EFFECT_TYPE_FIELD)
    e6:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
    e6:SetCode(EFFECT_SELF_ATTACK)
    e6:SetRange(LOCATION_MZONE)
    e6:SetTargetRange(1,0)
    c:RegisterEffect(e6)
    --Native SELF_ATTACK permission is player-wide; restrict only its excess ally targets.
    local e6a=Effect.CreateEffect(c)
    e6a:SetType(EFFECT_TYPE_FIELD)
    e6a:SetCode(EFFECT_CANNOT_SELECT_BATTLE_TARGET)
    e6a:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
    e6a:SetRange(LOCATION_MZONE)
    e6a:SetTargetRange(LOCATION_MZONE,0)
    e6a:SetTarget(function(e,tc) return not tc:IsCode(id) end)
    e6a:SetValue(function(e,tc) return tc:IsControler(e:GetHandlerPlayer()) end)
    c:RegisterEffect(e6a)
    --Counter
    local e7=Effect.CreateEffect(c)
	e7:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
    e7:SetProperty(EFFECT_FLAG_DELAY)
	e7:SetCode(EVENT_BATTLE_DESTROYING)
	e7:SetOperation(s.ctop)
	c:RegisterEffect(e7)
    --Atk up
	local e8=Effect.CreateEffect(c)
	e8:SetType(EFFECT_TYPE_SINGLE)
	e8:SetCode(EFFECT_UPDATE_ATTACK)
	e8:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e8:SetRange(LOCATION_MZONE)
	e8:SetValue(s.atkval)
	c:RegisterEffect(e8)
    --Special Summon Chara
	local e9=Effect.CreateEffect(c)
	e9:SetCategory(CATEGORY_REMOVE+CATEGORY_SPECIAL_SUMMON)
	e9:SetType(EFFECT_TYPE_IGNITION)
	e9:SetRange(LOCATION_MZONE)
	e9:SetCondition(s.spcon)
	e9:SetTarget(s.sptg)
	e9:SetOperation(s.spop)
	c:RegisterEffect(e9)
    --Change itself to defense position
	local e10=Effect.CreateEffect(c)
	e10:SetCategory(CATEGORY_POSITION)
	e10:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e10:SetCode(EVENT_PHASE+PHASE_END)
	e10:SetRange(LOCATION_MZONE)
	e10:SetCountLimit(1)
	e10:SetCondition(s.poscon)
	e10:SetOperation(s.posop)
	c:RegisterEffect(e10)
end
s.counter_place_list={COUNTER_LV}
s.listed_names={210144025}
s.listed_series={0x0f4a}
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
function s.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then
        Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
    end
end

function s.splimit(e,c,tp,sumtp,sumpos)
	return not (c:IsSetCard(0x0f4a) or c:IsCode(210144025))
end

function s.immval(e,te)
	return te:IsActiveType(TYPE_MONSTER) and e:GetHandlerPlayer()~=te:GetHandlerPlayer()and te:IsActivated()
end

function s.ctop(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    if not c:IsFaceup() or not c:IsLocation(LOCATION_MZONE) then return end
    local n=math.min(9,19-c:GetCounter(COUNTER_LV))
    while n>0 and not c:IsCanAddCounter(COUNTER_LV,n) do n=n-1 end
    if n<=0 then return end
    local opts={}
    for j=1,n do opts[j]=j end
    Duel.Hint(HINT_CARD,tp,id)
    c:AddCounter(COUNTER_LV,n==1 and 1 or Duel.AnnounceNumber(tp,table.unpack(opts)))
end
function s.atkval(e,c)
	return c:GetCounter(COUNTER_LV)*200
end

function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():GetCounter(COUNTER_LV)==19
end
function s.spfilter(c,e,tp)
	return c:IsCode(210144025) and c:IsCanBeSpecialSummoned(e,0,tp,false,true)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
    local c=e:GetHandler()
	if chk==0 then return c:IsAbleToRemove()
        and Duel.GetMZoneCount(tp,c)>0
        and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.spfilter),tp,LOCATION_GRAVE,0,1,nil,e,tp)
    end
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,c,1,0,0)
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE)
end
function s.spop(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    if not c:IsRelateToEffect(e) or not c:IsFaceup() or c:GetCounter(COUNTER_LV)~=19 then return end
    if Duel.Remove(c,POS_FACEUP,REASON_EFFECT)==0 or not c:IsLocation(LOCATION_REMOVED) then return end
    if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
    local tc=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.spfilter),tp,LOCATION_GRAVE,0,1,1,nil,e,tp):GetFirst()
    if tc and Duel.SpecialSummon(tc,0,tp,tp,false,true,POS_FACEUP)>0 then tc:CompleteProcedure() end
end
function s.poscon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsAttackPos() and Duel.GetTurnPlayer()==tp
end
function s.posop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsAttackPos() then
		Duel.ChangePosition(c,POS_FACEUP_DEFENSE)
	end
end