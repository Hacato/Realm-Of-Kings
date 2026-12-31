--Sword of The Ashened
--Equip Spell
local s,id=GetID()
function s.initial_effect(c)
	--Activate (Equip manually from hand)
	local e0=Effect.CreateEffect(c)
	e0:SetCategory(CATEGORY_EQUIP)
	e0:SetType(EFFECT_TYPE_ACTIVATE)
	e0:SetCode(EVENT_FREE_CHAIN)
	e0:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e0:SetTarget(s.target)
	e0:SetOperation(s.activate)
	c:RegisterEffect(e0)
	
	--Equip limit
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_EQUIP_LIMIT)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e1:SetValue(s.eqlimit)
	c:RegisterEffect(e1)
	
	--Equip from Hand/GY when Ashened Fusion is summoned
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))
	e2:SetCategory(CATEGORY_EQUIP)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetRange(LOCATION_HAND+LOCATION_GRAVE)
	e2:SetCountLimit(1,id)
	e2:SetCondition(s.equipcon)
	e2:SetTarget(s.equiptg)
	e2:SetOperation(s.equipop)
	c:RegisterEffect(e2)
	
	--Special Summon when sent to GY
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_TO_GRAVE)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetCountLimit(1,{id,1})
	e3:SetCondition(s.spcon)
	e3:SetTarget(s.sptg)
	e3:SetOperation(s.spop)
	c:RegisterEffect(e3)

	--Grant on any successful equip, including one performed by another card.
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
	e4:SetCode(EVENT_EQUIP)
	e4:SetRange(LOCATION_SZONE)
	e4:SetOperation(s.on_equip)
	c:RegisterEffect(e4)
end

--Manual equip target
function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and s.eqfilter(chkc) end
	if chk==0 then return Duel.IsExistingTarget(s.eqfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)
	Duel.SelectTarget(tp,s.eqfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,e:GetHandler(),1,0,0)
end

--Manual equip operation
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	local tc=Duel.GetFirstTarget()
	if e:GetHandler():IsRelateToEffect(e) and tc:IsRelateToEffect(e) and tc:IsFaceup() then
		Duel.Equip(tp,e:GetHandler(),tc)
	end
end

--Equip limit: DARK AND PYRO (changed from OR to AND)
function s.eqlimit(e,c)
	return c:IsAttribute(ATTRIBUTE_DARK) and c:IsRace(RACE_PYRO)
end

--The initial protection is temporary; the Quick Effect is available only while this Sword is equipped.
function s.on_equip(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local tc=c:GetEquipTarget()
	if tc and eg:IsContains(c) then s.grant(c,tc) end
end
function s.grant(c,tc)
	for _,code in ipairs({EFFECT_CANNOT_RELEASE,EFFECT_UNRELEASABLE_SUM,EFFECT_UNRELEASABLE_NONSUM,
		EFFECT_CANNOT_BE_MATERIAL,EFFECT_INDESTRUCTABLE_BATTLE,EFFECT_INDESTRUCTABLE_EFFECT,
		EFFECT_CANNOT_REMOVE,EFFECT_CANNOT_TO_GRAVE,EFFECT_CANNOT_TO_HAND,EFFECT_CANNOT_TO_DECK}) do
		local e=Effect.CreateEffect(c)
		e:SetType(EFFECT_TYPE_SINGLE)
		e:SetCode(code)
		e:SetValue(1)
		e:SetReset(RESET_EVENT|(RESETS_STANDARD&~RESET_TURN_SET)|RESET_PHASE|PHASE_END,2)
		tc:RegisterEffect(e)
	end
	local e=Effect.CreateEffect(c)
	e:SetDescription(aux.Stringid(id,2))
	e:SetCategory(CATEGORY_DESTROY|CATEGORY_HANDES)
	e:SetType(EFFECT_TYPE_QUICK_O)
	e:SetCode(EVENT_CHAINING)
	e:SetRange(LOCATION_MZONE)
	e:SetCountLimit(1,{id,2})
	e:SetLabelObject(c)
	e:SetCondition(s.qecon)
	e:SetTarget(s.qetg)
	e:SetOperation(s.qeop)
	e:SetReset(RESET_EVENT|RESETS_STANDARD)
	tc:RegisterEffect(e)
end

--Condition: Ashened Fusion Monster summoned
function s.equipcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(s.cfilter,1,nil,tp)
end

function s.cfilter(c,tp)
	return c:IsSetCard(0x1a5) and c:IsType(TYPE_FUSION) and c:IsFaceup()
end

--Filter for equip target (DARK AND PYRO)
function s.eqfilter(c)
	return c:IsFaceup() and c:IsAttribute(ATTRIBUTE_DARK) and c:IsRace(RACE_PYRO)
end

--Target for equip from Hand/GY
function s.equiptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		and Duel.IsExistingMatchingCard(s.eqfilter,tp,LOCATION_MZONE,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,e:GetHandler(),1,0,0)
end

--Operation: Equip from Hand/GY
function s.equipop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)
	local g=Duel.SelectMatchingCard(tp,s.eqfilter,tp,LOCATION_MZONE,0,1,1,nil)
	local tc=g:GetFirst()
	if tc then
		Duel.Equip(tp,c,tc)
	end
end

--Condition for Special Summon (must be sent from field)
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsPreviousLocation(LOCATION_ONFIELD)
end

--Filter for Special Summon (DARK AND PYRO, excluding previously equipped)
function s.spfilter(c,e,tp,exc)
	return c:IsAttribute(ATTRIBUTE_DARK) and c:IsRace(RACE_PYRO)
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false) and c~=exc
end

--Target for Special Summon from GY
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local exc=e:GetHandler():GetPreviousEquipTarget()
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp,exc) end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE)
	e:SetLabelObject(exc)
end

--Operation: Special Summon
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	local exc=e:GetLabelObject()
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.spfilter),tp,LOCATION_GRAVE,0,1,1,nil,e,tp,exc)
	if #g>0 then
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end

--Condition: Opponent activates Spell/Trap that affects monster on field
function s.qecon(e,tp,eg,ep,ev,re,r,rp)
	local sword=e:GetLabelObject()
	if not (sword:IsFaceup() and sword:GetEquipTarget()==e:GetHandler()) then return false end
	if not re:IsActiveType(TYPE_SPELL|TYPE_TRAP) or rp==tp then return false end
	
	--Targeted effects must actually select a monster in a Monster Zone.
	if re:IsHasProperty(EFFECT_FLAG_CARD_TARGET) then
		local tg=Duel.GetChainInfo(ev,CHAININFO_TARGET_CARDS)
		if tg and tg:IsExists(Card.IsLocation,1,nil,LOCATION_MZONE) then return true end
	end
	--Do not mistake an effect which only affects cards in the hand, GY or backrow
	--for a monster-affecting effect simply because it has a broad category.
	for _,cat in ipairs({CATEGORY_DESTROY,CATEGORY_REMOVE,CATEGORY_TOHAND,CATEGORY_TODECK,CATEGORY_TOGRAVE,
		CATEGORY_CONTROL,CATEGORY_DISABLE,CATEGORY_NEGATE,CATEGORY_POSITION,CATEGORY_ATKCHANGE,
		CATEGORY_DEFCHANGE,CATEGORY_RELEASE,CATEGORY_SET,CATEGORY_EQUIP,CATEGORY_DISABLE_SUMMON}) do
		for _,get in ipairs({Duel.GetOperationInfo,Duel.GetPossibleOperationInfo}) do
			local ex,g,ct,pl,loc=get(ev,cat)
			if ex and g and g:IsExists(Card.IsLocation,1,nil,LOCATION_MZONE) then return true end
			--For non-targeting removal, some official scripts specify only a location.
			--Do not interpret position/stat parameters as location masks.
			local removal=cat==CATEGORY_DESTROY or cat==CATEGORY_REMOVE or cat==CATEGORY_TOHAND
				or cat==CATEGORY_TODECK or cat==CATEGORY_TOGRAVE or cat==CATEGORY_RELEASE
			if ex and not g and removal and loc and (loc&LOCATION_MZONE)~=0 then
				if pl==PLAYER_ALL and Duel.GetFieldGroupCount(tp,LOCATION_MZONE,LOCATION_MZONE)>0 then return true end
				if (pl==0 or pl==1) and Duel.GetFieldGroupCount(pl,LOCATION_MZONE,0)>0 then return true end
			end
		end
	end

	return false
end

--Target for Quick Effect
function s.qetg(e,tp,eg,ep,ev,re,r,rp,chk)
	local b1=Duel.GetFieldGroupCount(tp,0,LOCATION_HAND)>0
	local b2=Duel.IsExistingMatchingCard(Card.IsDestructable,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil)
	if chk==0 then return b1 or b2 end
	local op=0
	if b1 and b2 then
		op=Duel.SelectOption(tp,aux.Stringid(id,3),aux.Stringid(id,4))
	elseif b1 then
		op=0
	else
		op=1
	end
	e:SetLabel(op)
	if op==0 then
		Duel.SetOperationInfo(0,CATEGORY_HANDES,nil,0,1-tp,1)
	else
		Duel.SetOperationInfo(0,CATEGORY_DESTROY,nil,1,0,LOCATION_ONFIELD)
	end
end

--Operation for Quick Effect
function s.qeop(e,tp,eg,ep,ev,re,r,rp)
	if e:GetLabel()==0 then
		local g=Duel.GetFieldGroup(tp,0,LOCATION_HAND)
		if #g>0 then
			local sg=g:RandomSelect(tp,1)
			Duel.SendtoGrave(sg,REASON_EFFECT+REASON_DISCARD)
		end
	else
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
		local g=Duel.SelectMatchingCard(tp,Card.IsDestructable,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,1,nil)
		if #g>0 then
			Duel.Destroy(g,REASON_EFFECT)
		end
	end
end