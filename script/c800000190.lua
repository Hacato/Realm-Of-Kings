--Droopy Tatsugiri
--Setcode: 0x24A2
local s,id=GetID()

function s.initial_effect(c)

	--Union procedure (WATER monster with 3000+ DEF)
	s.addunion(c)

	--Special Summon from hand
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,{id,1})
	e1:SetCondition(s.spcon)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)

	--Equip DEF boost
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_EQUIP)
	e3:SetCode(EFFECT_UPDATE_DEFENSE)
	e3:SetValue(1000)
	c:RegisterEffect(e3)

	--Equipped monster attacks using DEF
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_EQUIP)
	e4:SetCode(EFFECT_DEFENSE_ATTACK)
	e4:SetValue(1)
	c:RegisterEffect(e4)

	--Search when sent to GY
	local e5=Effect.CreateEffect(c)
	e5:SetDescription(aux.Stringid(id,1))
	e5:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e5:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e5:SetCode(EVENT_TO_GRAVE)
	e5:SetProperty(EFFECT_FLAG_DELAY)
	e5:SetCountLimit(1,{id,2})
	e5:SetTarget(s.thtg)
	e5:SetOperation(s.thop)
	c:RegisterEffect(e5)

end

--Union target
function s.unfilter(c)
	return c:IsFaceup()
	and c:IsAttribute(ATTRIBUTE_WATER)
	and c:GetBaseDefense()>=3000
end

--Special Summon condition
function s.spfilter(c)
	return c:IsFaceup()
	and c:IsAttribute(ATTRIBUTE_WATER)
	and c:GetBaseDefense()>=2000
end

function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	return Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_MZONE,0,1,nil)
end

function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then
		return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
	end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end

function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then
		Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
	end
end

--Search effect
function s.thfilter(c)
	return c:IsSetCard(0x24A2)
	and not c:IsCode(id)
	and c:IsAbleToHand()
end

function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil)
	end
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
function s.addunion(c)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetRange(LOCATION_MZONE)
 e:SetCategory(CATEGORY_EQUIP)
 e:SetDescription(1068)
 e:SetProperty(EFFECT_FLAG_CARD_TARGET)
 e:SetTarget(s.utg)
 e:SetOperation(s.uop)
 c:RegisterEffect(e)
 local e2=Effect.CreateEffect(c)
 e2:SetType(EFFECT_TYPE_IGNITION)
 e2:SetRange(LOCATION_SZONE)
 e2:SetDescription(2)
 e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
 e2:SetCondition(function(e) return e:GetHandler():GetEquipTarget()~=nil end)
 e2:SetTarget(s.untg)
 e2:SetOperation(s.unop)
 c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetType(EFFECT_TYPE_SINGLE)
 e3:SetCode(EFFECT_UNION_LIMIT)
 e3:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
 e3:SetValue(aux.UnionLimit(s.unfilter))
 c:RegisterEffect(e3)
 
end
function s.utg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 local c=e:GetHandler()
 if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_MZONE) and chkc~=c and chkc:IsFaceup() and s.unfilter(chkc) end
 if chk==0 then return c:GetFlagEffect(id)==0 and Duel.GetLocationCount(tp,LOCATION_SZONE)>0 and Duel.IsExistingTarget(aux.FaceupFilter(s.unfilter),tp,LOCATION_MZONE,0,1,c) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)
 Duel.SelectTarget(tp,aux.FaceupFilter(s.unfilter),tp,LOCATION_MZONE,0,1,1,c)
 Duel.SetOperationInfo(0,CATEGORY_EQUIP,c,1,0,0)
 c:RegisterFlagEffect(id,RESET_EVENT|(RESETS_STANDARD&~RESET_TOFIELD&~RESET_LEAVE)|RESET_PHASE|PHASE_END,0,1)
end
function s.uop(e,tp)
 local c,tc=e:GetHandler(),Duel.GetFirstTarget()
 if not c:IsRelateToEffect(e) or not c:IsFaceup() then return end
 if not tc or not tc:IsRelateToEffect(e) or not tc:IsFaceup() or not s.unfilter(tc) then Duel.SendtoGrave(c,REASON_EFFECT) return end
 if Duel.GetLocationCount(tp,LOCATION_SZONE)>0 and Duel.Equip(tp,c,tc,true) then
  aux.SetUnionState(c)
  if tc:IsAttackPos() and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then Duel.ChangePosition(tc,POS_FACEUP_DEFENSE) end
 end
end
function s.untg(e,tp,eg,ep,ev,re,r,rp,chk)
 local c=e:GetHandler()
 if chk==0 then return c:GetFlagEffect(id)==0 and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and c:IsCanBeSpecialSummoned(e,0,tp,true,false) end
 c:RegisterFlagEffect(id,RESET_EVENT|(RESETS_STANDARD&~RESET_TOFIELD&~RESET_LEAVE)|RESET_PHASE|PHASE_END,0,1)
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end
function s.unop(e,tp)
 local c=e:GetHandler()
 if c:IsRelateToEffect(e) and c:GetEquipTarget() then Duel.SpecialSummon(c,0,tp,tp,true,false,POS_FACEUP) end
end
