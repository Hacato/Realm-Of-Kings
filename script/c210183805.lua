--Psychic Armor Big Bang Blow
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
    --Destroy
	local e2=Effect.CreateEffect(c)
	e2:SetCategory(CATEGORY_DESTROY)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e2:SetCode(EVENT_DESTROYED)
	e2:SetCondition(s.descon)
	e2:SetTarget(s.destg)
	e2:SetOperation(s.desop)
	c:RegisterEffect(e2)
 local er=Effect.CreateEffect(c)
 er:SetType(EFFECT_TYPE_EQUIP+EFFECT_TYPE_CONTINUOUS)
 er:SetCode(EFFECT_DESTROY_REPLACE)
 er:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
 er:SetTarget(s.reptg)
 er:SetOperation(s.repop)
 c:RegisterEffect(er)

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
--Prevent destrcution
function s.reptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	local tg=c:GetEquipTarget()
	if chk==0 then return c and not c:IsStatus(STATUS_DESTROY_CONFIRMED)
		and c:IsDestructable() and tg and tg:IsReason(REASON_BATTLE) and not tg:IsReason(REASON_REPLACE) end
	return Duel.SelectEffectYesNo(tp,c,96)
end
function s.repop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local tg=c:GetEquipTarget()
    Duel.Hint(HINT_CARD,0,id)
	Duel.Destroy(c,REASON_EFFECT|REASON_REPLACE)
end
--Destroy
function s.descon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsReason(REASON_DESTROY) and c:IsReason(REASON_EFFECT) and re and re:GetHandler():IsSetCard(0xf102)
end
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	e:SetLabel(Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_ONFIELD,0,2,nil) and 1 or 0)
 local dg=Duel.GetFieldGroup(tp,LOCATION_MZONE,LOCATION_MZONE)
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,dg,#dg,0,0)
end
function s.cfilter(c)
    return c:IsFaceup() and c:IsSetCard(0xf102)
end
function s.desop(e,tp,eg,ep,ev,re,r,rp)
    local flag=e:GetLabel()==1
	local dg=Duel.GetFieldGroup(tp,LOCATION_MZONE,LOCATION_MZONE)
	if Duel.Destroy(dg,REASON_EFFECT)==0 then return end
    local og=Duel.GetOperatedGroup():Filter(function(c) return dg:IsContains(c) and c:IsPreviousLocation(LOCATION_MZONE) end,nil)
    local g1=og:Filter(Card.IsPreviousControler,nil,tp)
    local g2=og:Filter(Card.IsPreviousControler,nil,1-tp)
    local sum1=g1:GetSum(function(c) return math.max(0,c:GetTextAttack()) end)
    local sum2=g2:GetSum(function(c) return math.max(0,c:GetTextAttack()) end)
    if flag==true then
        Duel.BreakEffect()
        Duel.Damage(tp,sum1,REASON_EFFECT,true)
        Duel.Damage(1-tp,sum2,REASON_EFFECT,true)
        Duel.RDComplete()
    end
end