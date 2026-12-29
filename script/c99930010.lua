--OTNN Tail Red
--c99930010
--Scripted by Hacato
local s,id=GetID()

function s.initial_effect(c)
	c:EnableReviveLimit()

	--Xyz Summon: 2+ Warrior monsters with same Level
	Xyz.AddProcedure(c,aux.FilterBoolFunction(Card.IsRace,RACE_WARRIOR),nil,2,nil,nil,Xyz.InfiniteMats,nil,false,function(g) return g:GetClassCount(Card.GetLevel)==1 end)

	--(1) Gain Rank per material
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e1:SetCode(EVENT_PHASE+PHASE_STANDBY)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1)
	e1:SetOperation(s.rankup)
	c:RegisterEffect(e1)

	--(2) ATK gain on attack
	local e2=Effect.CreateEffect(c)
	e2:SetCategory(CATEGORY_ATKCHANGE)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e2:SetCode(EVENT_ATTACK_ANNOUNCE)
	e2:SetOperation(s.atkop)
	c:RegisterEffect(e2)

	--(3) Attach destroyed monster
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,0))
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e3:SetCode(EVENT_BATTLE_DESTROYING)
	e3:SetCondition(aux.bdocon)
	e3:SetTarget(s.atchtg)
	e3:SetOperation(s.atchop)
	c:RegisterEffect(e3)

	--(4) Negate targeting Xyz monsters
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,1))
	e4:SetCategory(CATEGORY_NEGATE+CATEGORY_ATKCHANGE)
	e4:SetType(EFFECT_TYPE_QUICK_O)
	e4:SetCode(EVENT_CHAINING)
	e4:SetRange(LOCATION_MZONE)
	e4:SetCountLimit(1,id)
	e4:SetCondition(s.negcon)
	e4:SetCost(s.negcost)
	e4:SetOperation(s.negop)
	c:RegisterEffect(e4)

	--(5) Continuous extra attack
	local e5=Effect.CreateEffect(c)
	e5:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e5:SetCode(EVENT_BATTLE_DESTROYING)
	e5:SetCondition(aux.bdocon)
	e5:SetCountLimit(1)
	e5:SetOperation(function(e,tp) if e:GetHandler():IsRelateToBattle() then Duel.ChainAttack() end end)
	c:RegisterEffect(e5)
end

--(2) ATK gain
function s.atkop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsFaceup() then
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_DAMAGE)
		e1:SetValue(c:GetRank()*100)
		c:RegisterEffect(e1)
	end
end

--(3) Attach destroyed monster
function s.atchtg(e,tp,eg,ep,ev,re,r,rp,chk)
 local c=e:GetHandler()
 local bc=c:GetBattleTarget()
 if chk==0 then return bc and bc:IsLocation(LOCATION_GRAVE) and not bc:IsHasEffect(EFFECT_NECRO_VALLEY) end
end

function s.atchop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local tc=c:GetBattleTarget()
	if c:IsRelateToEffect(e) and tc and tc:IsLocation(LOCATION_GRAVE) and not tc:IsHasEffect(EFFECT_NECRO_VALLEY) then
		Duel.Overlay(c,tc)
	end
end

--(4) Negate targeting Xyz monsters
function s.negcon(e,tp,eg,ep,ev,re,r,rp)
	return rp~=tp and re:IsActiveType(TYPE_MONSTER) and Duel.IsChainNegatable(ev)
end

function s.negcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():CheckRemoveOverlayCard(tp,1,REASON_COST) end
	e:GetHandler():RemoveOverlayCard(tp,1,1,REASON_COST)
end

function s.negop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if Duel.NegateActivation(ev) and c:IsFaceup() then
		local atk=re:GetHandler():GetBaseAttack()
		if atk>0 then
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_UPDATE_ATTACK)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
			e1:SetValue(math.floor(atk/2))
			c:RegisterEffect(e1)
		end
	end
end

--(5) Continuous extra attack condition
function s.extracon(e)
	local c=e:GetHandler()
	-- Must have opponent-owned material
	if not c:GetOverlayGroup():IsExists(function(tc)
		return tc:GetOwner()~=c:GetControler()
	end,1,nil) then
		return false
	end
	-- Must have destroyed a monster by battle this turn
	return c:GetBattledGroupCount()>0
end
function s.rankup(e,tp)
 local c=e:GetHandler()
 if not c:IsFaceup() or not c:IsRelateToEffect(e) then return end
 local ee=Effect.CreateEffect(c)
 ee:SetType(EFFECT_TYPE_SINGLE)
 ee:SetCode(EFFECT_UPDATE_RANK)
 ee:SetValue(1)
 ee:SetReset(RESET_EVENT|RESETS_STANDARD)
 c:RegisterEffect(ee)
end
