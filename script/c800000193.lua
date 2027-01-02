--Shiny Tatsugiri
local s,id=GetID()
local HAND_FLAG=id+1000
function s.initial_effect(c)
	--(1) Quick Effect: equip from hand to Level 8+ Tatsugiri you control, negate opponent monsters
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_EQUIP+CATEGORY_DISABLE)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetRange(LOCATION_HAND)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCondition(s.eqcon)
 e1:SetCountLimit(1)
 e1:SetCost(s.handcost)
	e1:SetTarget(s.eqtg)
	e1:SetOperation(s.eqop)
	c:RegisterEffect(e1)
	
	--(2) Union procedure (Dondozo)
	s.addunion(c)
	
	--(3) Equipped monster cannot be destroyed by card effects
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_EQUIP)
	e2:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
	e2:SetValue(1)
	c:RegisterEffect(e2)
	
	--(4) Sent to GY → place on bottom of deck, then draw 1
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))
	e3:SetCategory(CATEGORY_TODECK+CATEGORY_DRAW)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_TO_GRAVE)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetCountLimit(1,{id,4})
	e3:SetTarget(s.drtg)
	e3:SetOperation(s.drop)
	c:RegisterEffect(e3)
end

-- ────────────────────────────────────────────────────────────────
-- Effect (1): Quick Effect equip from hand
-- ────────────────────────────────────────────────────────────────
function s.handcost(e,tp,eg,ep,ev,re,r,rp,chk)
 local c=e:GetHandler()
 if chk==0 then return c:GetFlagEffect(HAND_FLAG)==0 end
 -- Each physical copy can activate the hand effect only once this turn,
 -- even while a chain is building or if it returns to the hand.
 c:RegisterFlagEffect(HAND_FLAG,RESET_PHASE|PHASE_END,0,1)
end
function s.eqcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsLocation(LOCATION_HAND) and e:GetHandler():IsControler(tp)
end

function s.eqfilter(c)
	return c:IsFaceup()
		and c:IsSetCard(0x24A2)
		and (c:IsLevelAbove(7) or (c:IsCode(800000372) and c:IsFaceup() and c:IsSummonType(SUMMON_TYPE_XYZ)))
end

function s.eqtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then
		return chkc:IsControler(tp)
			and chkc:IsLocation(LOCATION_MZONE)
			and s.eqfilter(chkc)
	end
	if chk==0 then
		return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
			and Duel.IsExistingTarget(s.eqfilter,tp,LOCATION_MZONE,0,1,nil)
	end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)
	Duel.SelectTarget(tp,s.eqfilter,tp,LOCATION_MZONE,0,1,1,nil)
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,e:GetHandler(),1,0,0)
end

function s.eqop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local tc=Duel.GetFirstTarget()
	if not c:IsRelateToEffect(e) then return end
	if not tc or not tc:IsRelateToEffect(e) or not tc:IsFaceup() then return end
	if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then return end
	if Duel.Equip(tp,c,tc,true) then
		local elim=Effect.CreateEffect(c)
		elim:SetType(EFFECT_TYPE_SINGLE)
		elim:SetCode(EFFECT_EQUIP_LIMIT)
		elim:SetProperty(EFFECT_FLAG_COPY_INHERIT+EFFECT_FLAG_OWNER_RELATE)
		elim:SetReset(RESET_EVENT+RESETS_STANDARD)
		elim:SetValue(function(ef,cc) return cc==tc end)
		c:RegisterEffect(elim)
		local g=tc:GetEquipGroup():Filter(function(c) return c:IsSetCard(0x24A2) and c:IsOriginalType(TYPE_MONSTER) end,nil)
		local ct=#g
		if ct==0 then return end
		local og=Duel.GetMatchingGroup(Card.IsFaceup,tp,0,LOCATION_MZONE,nil)
		if #og==0 then return end
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_NEGATE)
		local sg=og:Select(tp,0,math.min(ct,#og),nil)
		for sc in aux.Next(sg) do
			local ed=Effect.CreateEffect(c)
			ed:SetType(EFFECT_TYPE_SINGLE)
			ed:SetCode(EFFECT_DISABLE)
			ed:SetReset(RESET_EVENT+RESETS_STANDARD)
			sc:RegisterEffect(ed)
			local ee=Effect.CreateEffect(c)
			ee:SetType(EFFECT_TYPE_SINGLE)
			ee:SetCode(EFFECT_DISABLE_EFFECT)
			ee:SetReset(RESET_EVENT+RESETS_STANDARD)
			sc:RegisterEffect(ee)
		end
	end
end

-- ────────────────────────────────────────────────────────────────
-- Effect (2): Union procedure (Dondozo)
-- ────────────────────────────────────────────────────────────────
function s.unfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x14A2)
end

-- ────────────────────────────────────────────────────────────────
-- Effect (4): GY trigger — bottom of deck, draw 1
-- ────────────────────────────────────────────────────────────────
function s.drtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToDeck() and Duel.IsPlayerCanDraw(tp,1) end
	Duel.SetOperationInfo(0,CATEGORY_TODECK,e:GetHandler(),1,0,0)
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end

function s.drop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) and Duel.SendtoDeck(c,nil,SEQ_DECKBOTTOM,REASON_EFFECT)>0 and c:IsLocation(LOCATION_DECK) then
		Duel.Draw(tp,1,REASON_EFFECT)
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
