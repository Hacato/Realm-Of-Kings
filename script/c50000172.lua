--Splat Gear - Slosher
local s,id=GetID()
function s.initial_effect(c)
	--A monster can only be equipped with one Splat Gear at a time.
	local e0=Effect.CreateEffect(c)
	e0:SetDescription(1068)
	e0:SetCategory(CATEGORY_EQUIP)
	e0:SetType(EFFECT_TYPE_ACTIVATE)
	e0:SetCode(EVENT_FREE_CHAIN)
	e0:SetProperty(EFFECT_FLAG_CARD_TARGET|EFFECT_FLAG_CONTINUOUS_TARGET)
	e0:SetTarget(s.eqtg)
	e0:SetOperation(s.eqop)
	c:RegisterEffect(e0)
	local el=Effect.CreateEffect(c)
	el:SetType(EFFECT_TYPE_SINGLE)
	el:SetCode(EFFECT_EQUIP_LIMIT)
	el:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	el:SetValue(s.eqlimit)
	c:RegisterEffect(el)
	--Mandatory destruction substitution for an opponent's card.
	local er=Effect.CreateEffect(c)
	er:SetType(EFFECT_TYPE_EQUIP)
	er:SetCode(EFFECT_DESTROY_SUBSTITUTE)
	er:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
	er:SetValue(s.repval)
	c:RegisterEffect(er)
	--ATK increase
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_EQUIP)
	e1:SetCode(EFFECT_UPDATE_ATTACK)
	e1:SetValue(300)
	c:RegisterEffect(e1)
	--At the start of the Damage Step when the equipped monster attacks an opponent's monster, banish it.
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))
	e2:SetCategory(CATEGORY_REMOVE)
	e2:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_BATTLE_START)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCondition(s.rmcon)
	e2:SetTarget(s.rmtg)
	e2:SetOperation(s.rmop)
	c:RegisterEffect(e2)
end
s.listed_series={0x709}
function s.gearfilter(c)
	return c:IsSetCard(0x709) and c:IsType(TYPE_EQUIP) and c:IsType(TYPE_SPELL)
end
function s.eqfilter(c,e,tp)
	return c:IsFaceup() and c:IsMonster() and not c:GetEquipGroup():IsExists(s.gearfilter,1,e:GetHandler())
end
function s.eqlimit(e,c)
	return s.eqfilter(c,e,e:GetHandlerPlayer())
end
function s.eqtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and s.eqfilter(chkc,e,tp) end
	if chk==0 then return Duel.IsExistingTarget(s.eqfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil,e,tp) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)
	Duel.SelectTarget(tp,s.eqfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil,e,tp)
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,e:GetHandler(),1,0,0)
end
function s.eqop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local tc=Duel.GetFirstTarget()
	if c:IsRelateToEffect(e) and tc and tc:IsRelateToEffect(e) and s.eqfilter(tc,e,tp) then
		Duel.Equip(tp,c,tc)
	end
end
function s.repval(e,re,r,rp)
	return rp==1-e:GetHandlerPlayer() and (r&(REASON_BATTLE|REASON_EFFECT))~=0
end
function s.rmcon(e,tp,eg,ep,ev,re,r,rp)
	local ec=e:GetHandler():GetEquipTarget()
	local tc=Duel.GetAttackTarget()
	return ec and Duel.GetAttacker()==ec and tc and tc:IsControler(1-tp)
end
function s.rmtg(e,tp,eg,ep,ev,re,r,rp,chk)
	local tc=Duel.GetAttackTarget()
	if chk==0 then return tc and tc:IsAbleToRemove() end
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,tc,1,0,0)
end
function s.rmop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	local ec=c:GetEquipTarget()
	local tc=Duel.GetAttackTarget()
	if ec and Duel.GetAttacker()==ec and tc and tc:IsRelateToBattle() then
		Duel.Remove(tc,POS_FACEUP,REASON_EFFECT)
	end
end
