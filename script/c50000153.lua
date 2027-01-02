--Omni-Hero : XLR8
local s,id=GetID()
function s.initial_effect(c)
	c:EnableReviveLimit()
	Xyz.AddProcedure(c,aux.FilterBoolFunctionEx(Card.IsRace,RACE_MACHINE),4,2)
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_DIRECT_ATTACK)
	c:RegisterEffect(e1)
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_BATTLE_DAMAGE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,id)
	e2:SetCondition(s.condition)
	e2:SetCost(s.cost)
	e2:SetTarget(s.target)
	e2:SetOperation(s.operation)
	c:RegisterEffect(e2)
end
function s.battling(tp)
	local a=Duel.GetAttacker()
	if a and a:IsControler(tp) then return a end
	local b=Duel.GetAttackTarget()
	if b and b:IsControler(tp) then return b end
end
function s.zones(tp)
	local z=0
	for i=0,4 do
		if Duel.CheckLocation(tp,LOCATION_MZONE,i) then z=z|(1<<i) end
	end
	return z
end
function s.condition(e,tp,eg,ep,ev,re,r,rp)
	local tc=s.battling(tp)
	return ep==1-tp and ev>0 and tc and tc:IsFaceup() and tc:IsRace(RACE_MACHINE)
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:CheckRemoveOverlayCard(tp,1,REASON_COST) end
	c:RemoveOverlayCard(tp,1,1,REASON_COST)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	local tc=s.battling(tp)
	if chk==0 then return tc and tc:IsLocation(LOCATION_MZONE) and s.zones(tp)~=0 end
	Duel.SetTargetCard(tc)
end
function s.operation(e,tp,eg,ep,ev,re,r,rp)
	local tc=Duel.GetFirstTarget()
	local z=s.zones(tp)
	if not (tc and tc:IsRelateToEffect(e) and tc:IsFaceup() and tc:IsLocation(LOCATION_MZONE) and tc:IsControler(tp) and not tc:IsImmuneToEffect(e) and z~=0) then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOZONE)
	local seq=math.floor(math.log(Duel.SelectDisableField(tp,1,LOCATION_MZONE,0,0xff&~z),2))
	if Duel.MoveSequence(tc,seq) then
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_EXTRA_ATTACK)
		e1:SetValue(1)
		e1:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END)
		tc:RegisterEffect(e1)
	end
end
