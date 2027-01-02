--Stretchy Tatsugiri
local s,id=GetID()
function s.initial_effect(c)
	--Union procedure (Level 8 WATER monsters)
	s.addunion(c)

	--(1) Special Summon from hand
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.spcon)
 e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)

	--(2) Double attack on equipped monster
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_EQUIP)
	e2:SetCode(EFFECT_EXTRA_ATTACK_MONSTER)
	e2:SetValue(1)
	c:RegisterEffect(e2)

	--(3) Add Tatsugiri from GY when sent to GY
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))
	e3:SetCategory(CATEGORY_TOHAND)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetCode(EVENT_TO_GRAVE)
	e3:SetCountLimit(1,{id,1})
	e3:SetTarget(s.thtg)
	e3:SetOperation(s.thop)
	c:RegisterEffect(e3)
end

--Union target
function s.unfilter(c)
	return (c:IsLevel(8) or (c:IsCode(800000372) and c:IsFaceup() and c:IsSummonType(SUMMON_TYPE_XYZ))) and c:IsAttribute(ATTRIBUTE_WATER)
end

--Hand summon condition
function s.cfilter(c)
	return c:IsFaceup() and (c:IsLevel(8) or (c:IsCode(800000372) and c:IsFaceup() and c:IsSummonType(SUMMON_TYPE_XYZ))) and c:IsAttribute(ATTRIBUTE_WATER)
end
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	return Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_MZONE,0,1,nil)
end

function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
--Hand summon operation
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP) end
end

--Search Tatsugiri
function s.thfilter(c)
	return c:IsSetCard(0x24A2) and c:IsAbleToHand()
end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_GRAVE,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_GRAVE)
end
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_GRAVE,0,1,1,nil)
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
 local e4=Effect.CreateEffect(c)
 e4:SetType(EFFECT_TYPE_EQUIP)
 e4:SetCode(EFFECT_DESTROY_SUBSTITUTE)
 e4:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
 e4:SetValue(aux.UnionReplace(false))
 c:RegisterEffect(e4)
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
