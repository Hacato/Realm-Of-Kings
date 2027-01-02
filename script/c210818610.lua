--Harpie Lady Sparrow Formation
local s,id=GetID()
function s.initial_effect(c)
	--Activate
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.condition)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	--Activate 2
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,id)
	e2:SetHintTiming(0,TIMINGS_CHECK_MONSTER_E)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
 e2:SetCategory(CATEGORY_DESTROY|CATEGORY_DAMAGE)
 e2:SetCondition(s.condition2)
	e2:SetCost(s.cost)
	e2:SetTarget(s.target2)
	e2:SetOperation(s.operation)
	c:RegisterEffect(e2)
end
s.listed_names={CARD_HARPIE_LADY,CARD_HARPIE_LADY_SISTERS}
s.listed_series={0x64}
--Activate
function s.cfilter(c)
	return c:IsFaceup() and c:IsCode(CARD_HARPIE_LADY,CARD_HARPIE_LADY_SISTERS)
end
function s.condition(e,tp,eg,ep,ev,re,r,rp)
	local ct=Duel.GetMatchingGroupCount(s.cfilter,tp,LOCATION_MZONE,0,nil)
	return ct>0
end
function s.cfilter2(c)
	return c:IsFaceup() and c:IsSetCard(0x64)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
end
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local g=Duel.GetMatchingGroup(s.cfilter,tp,LOCATION_MZONE,0,nil)
	local ct=#g
 local used=0; if ct==0 then return end
	if ct>used and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then
 used=used+1
		Duel.Hint(HINT_OPSELECTED,1-tp,aux.Stringid(id,0))
        local e1=Effect.CreateEffect(c)
        e1:SetType(EFFECT_TYPE_FIELD)
        e1:SetCode(EFFECT_AVOID_BATTLE_DAMAGE)
        e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
        e1:SetTargetRange(1,0)
        e1:SetValue(1)
        e1:SetReset(RESET_PHASE+PHASE_END)
        Duel.RegisterEffect(e1,tp)
        local e2=Effect.CreateEffect(c)
        e2:SetType(EFFECT_TYPE_FIELD)
        e2:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
        e2:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
        e2:SetTargetRange(LOCATION_MZONE,0)
        e2:SetTarget(aux.TargetBoolFunction(Card.IsSetCard,0x64))
        e2:SetReset(RESET_PHASE+PHASE_END)
        e2:SetValue(1)
        Duel.RegisterEffect(e2,tp)
	end
	if ct>used and Duel.SelectYesNo(tp,aux.Stringid(id,1)) then
 used=used+1
		Duel.Hint(HINT_OPSELECTED, 1-tp,aux.Stringid(id,1))
        local e3=Effect.CreateEffect(c)
        e3:SetType(EFFECT_TYPE_FIELD)
        e3:SetCode(EFFECT_IMMUNE_EFFECT)
        e3:SetTargetRange(LOCATION_MZONE,0)
        e3:SetTarget(aux.TargetBoolFunction(Card.IsSetCard,0x64))
        e3:SetValue(s.efilter)
        e3:SetReset(RESET_PHASE|PHASE_END)
        e3:SetOwnerPlayer(tp)
        Duel.RegisterEffect(e3,tp)
	end
	if ct>used and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then
		Duel.Hint(HINT_OPSELECTED,1-tp,aux.Stringid(id,2))
        local e4=Effect.CreateEffect(c)
        e4:SetType(EFFECT_TYPE_FIELD)
        e4:SetCode(EFFECT_CANNOT_INACTIVATE)
        e4:SetReset(RESET_PHASE+PHASE_END)
        e4:SetLabel(tp)
 e4:SetValue(s.effectfilter)
        Duel.RegisterEffect(e4,tp)
        local e5=Effect.CreateEffect(c)
        e5:SetType(EFFECT_TYPE_FIELD)
        e5:SetCode(EFFECT_CANNOT_DISEFFECT)
        e5:SetReset(RESET_PHASE+PHASE_END)
        e5:SetLabel(tp)
 e5:SetValue(s.effectfilter)
        Duel.RegisterEffect(e5,tp)
	end
end
function s.efilter(e,re)
	return e:GetOwnerPlayer()~=re:GetOwnerPlayer()
end
function s.effectfilter(e,ct)
	local p=e:GetLabel()
	local te,tp,loc=Duel.GetChainInfo(ct,CHAININFO_TRIGGERING_EFFECT,CHAININFO_TRIGGERING_PLAYER,CHAININFO_TRIGGERING_LOCATION)
	return p==tp and te:GetHandler():IsSetCard(0x64) and loc&LOCATION_ONFIELD~=0
end
function s.condition2(e,tp)
 return Duel.GetMatchingGroupCount(s.cfilter,tp,LOCATION_MZONE,0,nil)>=3
end
function s.filter(c)
 return c:IsCode(86308219) and c:IsAbleToGraveAsCost()
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 local c=e:GetHandler()
 if chk==0 then return c:IsAbleToRemoveAsCost() and Duel.IsExistingMatchingCard(s.filter,tp,LOCATION_DECK,0,1,nil) end
 Duel.Remove(c,POS_FACEUP,REASON_COST)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
 Duel.SendtoGrave(Duel.SelectMatchingCard(tp,s.filter,tp,LOCATION_DECK,0,1,1,nil),REASON_COST)
end
function s.target2(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(1-tp) end
 if chk==0 then return Duel.IsExistingTarget(nil,tp,0,LOCATION_MZONE,1,nil) end
 local ct=math.min(Duel.GetMatchingGroupCount(s.cfilter,tp,LOCATION_MZONE,0,nil),Duel.GetFieldGroupCount(tp,0,LOCATION_MZONE))
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
 local g=Duel.SelectTarget(tp,nil,tp,0,LOCATION_MZONE,ct,ct,nil)
 Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,#g,0,0)
 Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,0)
end
function s.operation(e,tp)
 local g=Duel.GetTargetCards(e)
 if Duel.Destroy(g,REASON_EFFECT)>0 then
  local mg,atk=Duel.GetOperatedGroup():GetMaxGroup(Card.GetBaseAttack)
  if atk>0 then Duel.Damage(1-tp,atk,REASON_EFFECT) end
 end
end
