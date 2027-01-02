--Launchroid
local s,id=GetID()
function s.initial_effect(c)
	--Equip hand or field
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCategory(CATEGORY_EQUIP)
	e1:SetRange(LOCATION_HAND+LOCATION_MZONE)
    e1:SetCountLimit(1)
	e1:SetTarget(s.eqtg)
	e1:SetOperation(s.eqop)
	c:RegisterEffect(e1)
	--Increase ATK/DEF
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_EQUIP)
	e2:SetCode(EFFECT_UPDATE_ATTACK)
    e2:SetCondition(function(e) return e:GetHandler():GetEquipTarget() and e:GetHandler():GetEquipTarget():IsSetCard(0x16) end)
	e2:SetValue(500)
	c:RegisterEffect(e2)
    local e3=e2:Clone()
    e3:SetCode(EFFECT_UPDATE_DEFENSE)
    c:RegisterEffect(e3)
    --Immune
    local e4=e2:Clone()
    e4:SetCode(EFFECT_IMMUNE_EFFECT)
    e4:SetCondition(function(e) return e:GetHandler():GetEquipTarget() and e:GetHandler():GetEquipTarget():IsSetCard(0x16) and e:GetHandler():GetEquipTarget():IsType(TYPE_FUSION) end)
    e4:SetValue(s.efilter)
    c:RegisterEffect(e4)
    --Equip from GY
    local e5=Effect.CreateEffect(c)
    e5:SetDescription(aux.Stringid(id,1))
    e5:SetCategory(CATEGORY_EQUIP)
    e5:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
    e5:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DAMAGE_STEP)
    e5:SetCode(EVENT_TO_GRAVE)
    e5:SetCountLimit(1,id)
    e5:SetTarget(s.eqtg)
    e5:SetOperation(s.eqop2)
    c:RegisterEffect(e5)

end
s.listed_series={0x16}

--[Equip from hand or field]
function s.filter(c)
	return c:IsFaceup() and c:IsSetCard(0x16) and c:IsMonster()
end
function s.eqtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and s.filter(chkc) end
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		and Duel.IsExistingTarget(s.filter,tp,LOCATION_MZONE,0,1,e:GetHandler()) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)
	Duel.SelectTarget(tp,s.filter,tp,LOCATION_MZONE,0,1,1,e:GetHandler())
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,e:GetHandler(),1,0,0)
end
function s.eqop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	local tc=Duel.GetFirstTarget()
	if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 or tc:IsFacedown() or not tc:IsRelateToEffect(e) then
		return
	end
	if not Duel.Equip(tp,c,tc,true) then return end
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_EQUIP_LIMIT)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD)
	e1:SetValue(s.eqlimit)
	c:RegisterEffect(e1)
end
function s.eqlimit(e,c)
	return c:IsSetCard(0x16) and c:IsMonster()
end

--[Immune]
function s.efilter(e,re)
	return e:GetHandlerPlayer()~=re:GetOwnerPlayer()
end

--[Equip from GY]
function s.atkfilter(c)
	return c:IsFaceup() and c:GetAttack()>0
end
function s.eqop2(e,tp,eg,ep,ev,re,r,rp)
 local c=e:GetHandler()
 local prev=c:GetPreviousEquipTarget()
 local was_battle=c:IsReason(REASON_BATTLE) or (c:IsReason(REASON_LOST_TARGET) and prev and prev:IsReason(REASON_BATTLE) and prev:IsReason(REASON_DESTROY))
 local tc=Duel.GetFirstTarget()
 if not c:IsRelateToEffect(e) or Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 or not tc or tc:IsFacedown() or not tc:IsRelateToEffect(e) then return end
 if not Duel.Equip(tp,c,tc,true) then return end
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_SINGLE)
 e1:SetCode(EFFECT_EQUIP_LIMIT)
 e1:SetReset(RESETS_STANDARD|RESET_EVENT)
 e1:SetValue(s.eqlimit)
 c:RegisterEffect(e1)
 local g=Duel.GetMatchingGroup(s.atkfilter,tp,0,LOCATION_MZONE,nil)
 if was_battle and #g>0 and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then
  Duel.BreakEffect()
  for sc in g:Iter() do
   local e2=Effect.CreateEffect(c)
   e2:SetType(EFFECT_TYPE_SINGLE)
   e2:SetCode(EFFECT_SET_ATTACK_FINAL)
   e2:SetValue(0)
   e2:SetReset(RESETS_STANDARD_PHASE_END)
   sc:RegisterEffect(e2)
  end
 end
end
