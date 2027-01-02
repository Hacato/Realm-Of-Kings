--Armor of the Underground - Manly Bandana
local s,id=GetID()
function s.initial_effect(c)
	aux.AddEquipProcedure(c,nil,aux.FilterBoolFunction(Card.IsCode,210144001))
    --Atk up
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_EQUIP)
	e2:SetCode(EFFECT_UPDATE_DEFENSE)
	e2:SetValue(700)
	c:RegisterEffect(e2)
    --indes
	local e3=Effect.CreateEffect(c)
    e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
    e3:SetCode(EFFECT_DESTROY_REPLACE)
    e3:SetRange(LOCATION_SZONE)
    e3:SetTarget(s.reptg)
    e3:SetValue(s.repval)
    e3:SetOperation(s.repop)
	c:RegisterEffect(e3)
    --Destroy
    local e4=Effect.CreateEffect(c)
	e4:SetCategory(CATEGORY_DESTROY)
	e4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e4:SetCode(EVENT_EQUIP)
	e4:SetRange(LOCATION_SZONE)
	e4:SetCondition(s.descon)
	e4:SetOperation(s.desop)
	c:RegisterEffect(e4)
    --Search
	local e5=Effect.CreateEffect(c)
	e5:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e5:SetType(EFFECT_TYPE_IGNITION)
    e5:SetRange(LOCATION_GRAVE)
	e5:SetCondition(aux.exccon)
    e5:SetCost(s.thcost)
	e5:SetTarget(s.thtg)
	e5:SetOperation(s.thop)
	c:RegisterEffect(e5)
end
s.listed_names={210144001,id}
s.listed_series={0x0f5b}
function s.reptg(e,tp,eg,ep,ev,re,r,rp,chk)
 local c=e:GetHandler()
 local ec=c:GetEquipTarget()
 if chk==0 then return ec and c:GetFlagEffect(id)==0 and eg:IsContains(ec) and not ec:IsReason(REASON_REPLACE) and ec:IsReason(REASON_BATTLE|REASON_EFFECT) end
 c:RegisterFlagEffect(id,RESET_EVENT|RESETS_STANDARD,0,1)
 e:SetLabelObject(ec)
 return true
end
function s.repval(e,c) return c==e:GetLabelObject() end
function s.repop(e,tp,eg,ep,ev,re,r,rp)
 local ec=e:GetLabelObject()
 if not ec or not ec:IsFaceup() or not ec:IsLocation(LOCATION_MZONE) then return end
 local g=Duel.GetMatchingGroup(Card.IsFaceup,tp,LOCATION_MZONE,LOCATION_MZONE,nil)
 local tg,val=g:GetMaxGroup(Card.GetAttack)
 if not tg or #tg==0 then return end
 if #tg>1 then Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP) tg=tg:Select(tp,1,1,nil) end
 local e1=Effect.CreateEffect(e:GetHandler())
 e1:SetType(EFFECT_TYPE_SINGLE)
 e1:SetCode(EFFECT_UPDATE_ATTACK)
 e1:SetValue(val)
 e1:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END)
 ec:RegisterEffect(e1)
 local e2=e1:Clone()
 e2:SetCode(EFFECT_UPDATE_DEFENSE)
 ec:RegisterEffect(e2)
end

function s.desfilter(c,tp,target)
 return c:IsSetCard(0x0f5b) and c:IsLocation(LOCATION_SZONE) and c:IsControler(tp) and c:GetEquipTarget()==target
end
function s.descon(e,tp,eg,ep,ev,re,r,rp)
 local c=e:GetHandler()
 local target=c:GetEquipTarget()
 return target and eg:IsExists(s.desfilter,1,c,tp,target)
end
function s.desop(e,tp,eg,ep,ev,re,r,rp)
    Duel.Destroy(e:GetHandler(),REASON_EFFECT)
end

function s.thcost(e,tp,eg,ep,ev,re,r,rp,chk)
    local c=e:GetHandler()
    if chk==0 then return c:IsAbleToDeckAsCost() end
    Duel.SendtoDeck(c,nil,SEQ_DECKSHUFFLE,REASON_COST)
end
function s.thfilter(c)
	return c:IsSetCard(0x0f5b) and c:IsType(TYPE_EQUIP) and c:IsAbleToHand() and not c:IsCode(id)
end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
	if #g>0 then
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,g)
	end
end