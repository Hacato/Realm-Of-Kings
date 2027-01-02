--Psychic Armor Burning Knuckle
local s,id=GetID()
function s.initial_effect(c)
	c:SetUniqueOnField(1,0,id)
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
    local el=Effect.CreateEffect(c)
    el:SetType(EFFECT_TYPE_SINGLE)
    el:SetCode(EFFECT_EQUIP_LIMIT)
    el:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
    el:SetValue(s.eqlimit)
    c:RegisterEffect(el)
    --Increase ATK & DEF
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_EQUIP)
	e2:SetCode(EFFECT_UPDATE_DEFENSE)
	e2:SetValue(1000)
	c:RegisterEffect(e2)
    local e3=e2:Clone()
    e3:SetCode(EFFECT_UPDATE_ATTACK)
    e3:SetValue(s.val)
    c:RegisterEffect(e3)
    local er=Effect.CreateEffect(c)
    er:SetType(EFFECT_TYPE_EQUIP|EFFECT_TYPE_CONTINUOUS)
    er:SetCode(EFFECT_DESTROY_REPLACE)
    er:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
    er:SetTarget(s.reptg)
    er:SetOperation(s.repop)
    c:RegisterEffect(er)
    --Reduce ATK & DEF
    local e4=Effect.CreateEffect(c)
	e4:SetCategory(CATEGORY_ATKCHANGE+CATEGORY_DEFCHANGE)
	e4:SetProperty(EFFECT_FLAG_DELAY)
	e4:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e4:SetCode(EVENT_DESTROYED)
	e4:SetCondition(s.chcon)
	e4:SetTarget(s.chtg)
	e4:SetOperation(s.chop)
	c:RegisterEffect(e4)
end
s.listed_names={210183801}
s.listed_series={0xf102}
--Native equip target and permanent exact-name equip limit.
function s.eqcon(e,tp,eg,ep,ev,re,r,rp)
    return e:GetHandler():CheckUniqueOnField(tp,LOCATION_SZONE)
end
function s.headfilter(c)
    return c:IsFaceup() and c:IsCode(210183801)
end
function s.eqtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
    if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and s.headfilter(chkc) end
    if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
        and Duel.IsExistingTarget(s.headfilter,tp,LOCATION_MZONE,0,1,nil) end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)
    Duel.SelectTarget(tp,s.headfilter,tp,LOCATION_MZONE,0,1,1,nil)
    Duel.SetOperationInfo(0,CATEGORY_EQUIP,e:GetHandler(),1,tp,LOCATION_HAND)
end
function s.eqop(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    local tc=Duel.GetFirstTarget()
    if c:IsRelateToEffect(e) and c:CheckUniqueOnField(tp,LOCATION_SZONE)
      and Duel.GetLocationCount(tp,LOCATION_SZONE)>0 and tc and tc:IsRelateToEffect(e)
      and tc:IsLocation(LOCATION_MZONE) and tc:IsControler(tp) and s.headfilter(tc) then
        Duel.Equip(tp,c,tc,true)
    end
end
function s.eqlimit(e,c)
    return s.headfilter(c)
end

--Increase ATK & DEF
function s.filter(c)
	return c:IsFaceup() and c:IsSetCard(0xf102)
end
function s.val(e,c)
	return Duel.GetMatchingGroupCount(s.filter,c:GetControler(),LOCATION_ONFIELD,0,nil)*400
end
--Prevent destrcution
function s.reptg(e,tp,eg,ep,ev,re,r,rp,chk)
    local c=e:GetHandler()
    local ec=c:GetEquipTarget()
    if chk==0 then return ec and eg:IsContains(ec) and (r&REASON_BATTLE)~=0
      and not c:IsReason(REASON_REPLACE) and not c:IsStatus(STATUS_DESTROY_CONFIRMED) and c:IsDestructable(e) end
    return true
end
function s.repop(e,tp,eg,ep,ev,re,r,rp)
    Duel.Destroy(e:GetHandler(),REASON_EFFECT|REASON_REPLACE)
end
--Reduce ATK & DEF
function s.chcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsReason(REASON_DESTROY) and c:IsReason(REASON_EFFECT) and re and re:GetHandler():IsSetCard(0xf102)
end
function s.cfilter(c)
    return c:IsSetCard(0xf102) and c:IsMonster() and (not c:IsLocation(LOCATION_MZONE) or c:IsFaceup())
end
function s.chtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsFaceup,tp,0,LOCATION_MZONE,1,nil) 
		and Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_MZONE+LOCATION_GRAVE,0,1,nil) end
end
function s.chop(e,tp,eg,ep,ev,re,r,rp)
	local g=Duel.GetMatchingGroup(Card.IsFaceup,tp,0,LOCATION_MZONE,nil)
	local g2=Duel.GetMatchingGroup(s.cfilter,tp,LOCATION_MZONE+LOCATION_GRAVE,0,nil)
    local ct=g2:GetClassCount(Card.GetCode)
	for tc in aux.Next(g) do
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetValue(-400*ct)
		e1:SetReset(RESET_EVENT|RESETS_STANDARD)
		tc:RegisterEffect(e1)
		local e2=e1:Clone()
		e2:SetCode(EFFECT_UPDATE_DEFENSE)
		tc:RegisterEffect(e2)
	end
end
