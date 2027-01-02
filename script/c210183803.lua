--Psychic Armor Over Boost
local s,id=GetID()
function s.initial_effect(c)
	c:SetUniqueOnField(1,0,id,LOCATION_ONFIELD)
    --Equip
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCategory(CATEGORY_EQUIP)
    e1:SetRange(LOCATION_HAND)
	e1:SetCondition(s.eqcon)
	e1:SetTarget(s.eqtg)
	e1:SetOperation(s.eqop)
	c:RegisterEffect(e1)
    --Increase DEF
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_EQUIP)
	e2:SetCode(EFFECT_UPDATE_DEFENSE)
	e2:SetValue(1000)
	c:RegisterEffect(e2)
	--Damage
	local e3=Effect.CreateEffect(c)
	e3:SetCategory(CATEGORY_DAMAGE)
	e3:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_DELAY)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e3:SetCode(EVENT_DESTROYED)
	e3:SetCondition(s.damcon)
	e3:SetTarget(s.damtg)
	e3:SetOperation(s.damop)
	c:RegisterEffect(e3)
 local e4=Effect.CreateEffect(c)
 e4:SetType(EFFECT_TYPE_EQUIP)
 e4:SetCode(EFFECT_DIRECT_ATTACK)
 c:RegisterEffect(e4)
 local e5=Effect.CreateEffect(c)
 e5:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
 e5:SetCode(EVENT_PRE_DAMAGE_CALCULATE)
 e5:SetRange(LOCATION_SZONE)
 e5:SetCondition(s.atkcon)
 e5:SetOperation(s.atkop)
 c:RegisterEffect(e5)
 local e6=Effect.CreateEffect(c)
 e6:SetCategory(CATEGORY_DESTROY)
 e6:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
 e6:SetRange(LOCATION_SZONE)
 e6:SetCode(EVENT_PHASE+PHASE_END)
 e6:SetCountLimit(1)
 e6:SetCondition(s.descon)
 e6:SetTarget(s.destg)
 e6:SetOperation(s.desop)
 c:RegisterEffect(e6)

end
s.listed_names={210183801}
s.listed_series={0xf102}
--Equip
function s.eqcon(e,tp,eg,ep,ev,re,r,rp)
    return e:GetHandler():CheckUniqueOnField(tp,LOCATION_SZONE)
end
function s.filter(c)
	return c:IsFaceup() and c:IsCode(210183801)
end
function s.eqtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and s.filter(chkc) end
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		and Duel.IsExistingTarget(s.filter,tp,LOCATION_MZONE,0,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)
	Duel.SelectTarget(tp,s.filter,tp,LOCATION_MZONE,0,1,1,nil)
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,e:GetHandler(),1,0,0)
	
end
function s.eqop(e,tp,eg,ep,ev,re,r,rp)
 local c=e:GetHandler()
 local tc=Duel.GetFirstTarget()
 if not c:IsRelateToEffect(e) then return end
 if Duel.GetLocationCount(tp,LOCATION_SZONE)>0 and c:CheckUniqueOnField(tp,LOCATION_SZONE)
 and tc and tc:IsRelateToEffect(e) and tc:IsControler(tp) and s.filter(tc)
 and Duel.Equip(tp,c,tc,true) then
  local e1=Effect.CreateEffect(c)
  e1:SetType(EFFECT_TYPE_SINGLE)
  e1:SetCode(EFFECT_EQUIP_LIMIT)
  e1:SetReset(RESETS_STANDARD)
  e1:SetValue(s.eqlimit)
  e1:SetLabelObject(tc)
  c:RegisterEffect(e1)
 end
end
function s.eqlimit(e,c)
	return c==e:GetLabelObject()
end
function s.atkcon(e,tp,eg,ep,ev,re,r,rp)
 local c=e:GetHandler()
 local tc=c:GetEquipTarget()
 return tc and tc==Duel.GetAttacker() and Duel.GetAttackTarget()==nil and tc:IsHasEffect(EFFECT_DIRECT_ATTACK)
  and Duel.IsExistingMatchingCard(aux.NOT(Card.IsHasEffect),tp,0,LOCATION_MZONE,1,nil,EFFECT_IGNORE_BATTLE_TARGET)
end
function s.atkop(e,tp,eg,ep,ev,re,r,rp)
 local c=e:GetHandler()
 local tc=c:GetEquipTarget()
 if not tc then return end
 local g=Group.CreateGroup()
 for _,eff in ipairs({tc:GetCardEffect(EFFECT_DIRECT_ATTACK)}) do
  if eff:GetOwner() then g:AddCard(eff:GetOwner()) end
 end
 if #g==0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EFFECT)
 local ec=#g==1 and g:GetFirst() or g:Select(tp,1,1,nil):GetFirst()
 if ec==c then c:RegisterFlagEffect(id,RESETS_STANDARD_PHASE_END,0,1) end
end
--Destroy itself
function s.descon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():GetFlagEffect(id)>0 and e:GetHandler():GetEquipTarget()~=nil
end
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,e:GetHandler(),1,0,0)
end
function s.desop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then
        Duel.Destroy(c,REASON_EFFECT)
    end
end
--Damage
function s.damcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsReason(REASON_DESTROY) and c:IsReason(REASON_EFFECT) and re and re:GetHandler():IsSetCard(0xf102)
end
function s.damtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.SetTargetPlayer(1-tp)
	Duel.SetTargetParam(1000)
	Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,1000)
end
function s.damop(e,tp,eg,ep,ev,re,r,rp)
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	Duel.Damage(p,d,REASON_EFFECT)
end