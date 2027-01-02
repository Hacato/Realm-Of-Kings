--CREATION-Eyes Atomic Dragon
local s,id,o=GetID()
function s.initial_effect(c)
	Xyz.AddProcedure(c,nil,2,2)--,s.ovfilter,aux.Stringid(s,0),2,s.xyzop)
	c:EnableReviveLimit()
	Pendulum.AddProcedure(c,false)
	--You can also Xyz Summon this card by using 2 scale 4 monsters from your pendulum zone as material. 
	local e0=Effect.CreateEffect(c)
	e0:SetDescription(aux.Stringid(id,0))
	e0:SetProperty(EFFECT_FLAG_UNCOPYABLE)
	e0:SetType(EFFECT_TYPE_FIELD)
	e0:SetCode(EFFECT_SPSUMMON_PROC)
	e0:SetRange(LOCATION_EXTRA)
	e0:SetCondition(s.xyzcon)
	e0:SetOperation(s.xyzop)
	e0:SetValue(SUMMON_TYPE_XYZ)
	c:RegisterEffect(e0)
	--When this card is Xyz Summoned using 2 monsters with different levels: add 2 "CREATION" Pendulum monsters from face-up in your extra deck or GY to your hand. 
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,3))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TOHAND)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCondition(s.addcon)
	e1:SetTarget(s.addtg)
	e1:SetOperation(s.addop)
	c:RegisterEffect(e1)
	--You can use 2 materials: Special Summon, 2 "CREATION" monsters from your deck, or, if you control 1 other "CREATION" Xyz Monster, up to 2 monster(s) from  your deck or GY and if you do, destroy 1 card in your Pendulum Zone. During the end phase of the turn this effect was activated: Place this card in the Pendulum Zone.
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,4))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_DESTROY)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCost(s.speco)
	e2:SetTarget(s.spetg)
	e2:SetOperation(s.speop)
	c:RegisterEffect(e2)
	--Once per turn: You can target 1 card you control and 1 card your opponent controls; Destroy those cards, then, if you destroyed a "CREATION" Pendulum monster, you can Special Summon 1 monster from your deck. 
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))
	e3:SetCategory(CATEGORY_DESTROY+CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e3:SetRange(LOCATION_PZONE)
	e3:SetCountLimit(1,id)
	e3:SetTarget(s.target)
	e3:SetOperation(s.operation)
	c:RegisterEffect(e3)
	--Once per turn: You can target 1 other card in a Pendulum Zone; this card's Pendulum Scale becomes equal to that target's Pendulum Scale, until the end of this turn.
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,6))
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_PZONE)
	e2:SetCountLimit(1)
	e2:SetTarget(s.pentg)
	e2:SetOperation(s.penop)
	c:RegisterEffect(e2)
end
s.pendulum_level=2
function s.xyzcon(e,c,og)
 if c==nil then return true end
 if c:IsFaceup() then return false end
 local tp=c:GetControler()
 local a,b=Duel.GetFieldCard(tp,LOCATION_PZONE,0),Duel.GetFieldCard(tp,LOCATION_PZONE,1)
 return a and b and a:IsFaceup() and b:IsFaceup() and a:IsType(TYPE_PENDULUM) and b:IsType(TYPE_PENDULUM)
  and a:GetScale()==2 and b:GetScale()==2 and a:IsCanBeXyzMaterial(c,tp) and b:IsCanBeXyzMaterial(c,tp)
  and Duel.GetLocationCountFromEx(tp,tp,nil,c)>0
end
function s.xyzop(e,tp,eg,ep,ev,re,r,rp,c,og)
 local a,b=Duel.GetFieldCard(tp,LOCATION_PZONE,0),Duel.GetFieldCard(tp,LOCATION_PZONE,1)
 local g=Group.FromCards(a,b)
 c:SetMaterial(g)
 Duel.Overlay(c,g,true)
end
function s.valcheck(e,c)
	local g=c:GetMaterial()--:Filter(Card.IsLevel,nil)
	if g:GetClassCount(Card.GetLevel)==2 then e:GetLabelObject():SetLabel(1) end
end
function s.filter(c)
	return c:IsSetCard(0x8df) and c:IsType(TYPE_PENDULUM) and c:IsAbleToHand() and (not c:IsLocation(LOCATION_EXTRA) or c:IsFaceup())
end
function s.addcon(e,tp,eg,ep,ev,re,r,rp)
	local g=e:GetHandler():GetMaterial()
	return e:GetHandler():IsXyzSummoned() and #g==2 and g:FilterCount(Card.HasLevel,nil)==2 and g:GetClassCount(Card.GetLevel)==2
end
function s.addtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.filter,tp,LOCATION_EXTRA|LOCATION_GRAVE,0,2,nil) end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,2,tp,LOCATION_EXTRA|LOCATION_GRAVE)
end
function s.addop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectMatchingCard(tp,s.filter,tp,LOCATION_EXTRA|LOCATION_GRAVE,0,2,2,nil)
	if g:GetCount()>0 then
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,g)
	end
end
--You can use 2 materials: Special Summon, 2 "CREATION" monsters from your deck, or, if you control 1 other "CREATION" Xyz Monster, up to 2 monster(s) from  your deck or GY and if you do, destroy 1 card in your Pendulum Zone. During the end phase of the turn this effect was activated: Place this card in the Pendulum Zone.
function s.speco(e,tp,eg,ep,ev,re,r,rp,chk)
  if chk==0 then return e:GetHandler():CheckRemoveOverlayCard(tp,2,REASON_COST) end
  e:GetHandler():RemoveOverlayCard(tp,2,2,REASON_COST)
end
function s.spefil(c,e,tp)
	return c:IsSetCard(0x8df) and c:IsMonster() and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.spefil2(c,e,tp)
	return c:IsMonster() and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.xyzfilter(c)
	return c:IsFaceup() and c:IsType(TYPE_XYZ) and c:IsSetCard(0x8df)
end
function s.spetg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
		if ft<1 then return false end
		local c=e:GetHandler()
		local has_other_xyz=Duel.IsExistingMatchingCard(s.xyzfilter,tp,LOCATION_MZONE,0,1,c)
		if has_other_xyz then
			-- At least 1 monster in Deck or GY
			return Duel.IsExistingMatchingCard(s.spefil2,tp,LOCATION_DECK|LOCATION_GRAVE,0,1,nil,e,tp)
		else
			-- Exactly 2 "CREATION" monsters in Deck
			return ft>=2 and not Duel.IsPlayerAffectedByEffect(tp,CARD_BLUEEYES_SPIRIT) and Duel.IsExistingMatchingCard(s.spefil,tp,LOCATION_DECK,0,2,nil,e,tp)
		end
	end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK|LOCATION_GRAVE)
end
function s.speop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
		-- Place this card in the Pendulum Zone during the End Phase
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		e1:SetCode(EVENT_PHASE+PHASE_END)
		e1:SetCountLimit(1)
		e1:SetOperation(function(e2,tp2)
			local tc=e2:GetLabelObject()
			if tc and tc:IsLocation(LOCATION_MZONE) and tc:IsFaceup() and tc:GetControler()==tp2 and tc:GetFlagEffect(id)>0 then
				Duel.MoveToField(tc,tp2,tp2,LOCATION_PZONE,POS_FACEUP,true)
			end
		end)
		e1:SetLabelObject(c)
		c:RegisterFlagEffect(id,RESETS_STANDARD_PHASE_END,0,1)
		e1:SetReset(RESET_PHASE|PHASE_END)
		Duel.RegisterEffect(e1,tp)
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<1 then return end
	local has_other_xyz=Duel.IsExistingMatchingCard(s.xyzfilter,tp,LOCATION_MZONE,0,1,c)

	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local g
	local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
	if Duel.IsPlayerAffectedByEffect(tp,CARD_BLUEEYES_SPIRIT) then ft=1 end
	if has_other_xyz then
		-- Up to 2 monsters of any type from Deck and/or GY
		g=Duel.SelectMatchingCard(tp,s.spefil2,tp,LOCATION_DECK|LOCATION_GRAVE,0,1,math.min(2,ft),nil,e,tp)
	else
		-- Exactly 2 "CREATION" monsters from Deck
		if ft<2 then return end
		g=Duel.SelectMatchingCard(tp,s.spefil,tp,LOCATION_DECK,0,2,2,nil,e,tp)
	end
	if #g==0 then return end

	local ct=Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	if ct>0 then
		-- Destroy 1 card in your Pendulum Zone
		if Duel.IsExistingMatchingCard(aux.TRUE,tp,LOCATION_PZONE,0,1,nil) then
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
			local dg=Duel.SelectMatchingCard(tp,aux.TRUE,tp,LOCATION_PZONE,0,1,1,nil)
			if #dg>0 then
				Duel.Destroy(dg,REASON_EFFECT)
			end
		end


	end
end
function s.pendop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	Duel.MoveToField(c,tp,tp,LOCATION_PZONE,POS_FACEUP,true)
end
--Once per turn: You can target 1 card you control and 1 card your opponent controls; Destroy those cards, then, if you destroyed a "CREATION" Pendulum monster, you can Special Summon 1 monster from your deck. 
function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return false end
	if chk==0 then return Duel.IsExistingTarget(nil,tp,LOCATION_ONFIELD,0,1,nil)
		and Duel.IsExistingTarget(nil,tp,0,LOCATION_ONFIELD,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
	local g1=Duel.SelectTarget(tp,nil,tp,LOCATION_ONFIELD,0,1,1,nil)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
	local g2=Duel.SelectTarget(tp,nil,tp,0,LOCATION_ONFIELD,1,1,nil)
	g1:Merge(g2)
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g1,2,0,0)
end
function s.monfilter(c,e,tp)
	return c:IsMonster() and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local g=Duel.GetTargetCards(e)
	if #g==0 then return end
	if Duel.Destroy(g,REASON_EFFECT)~=0 then
		local dg=Duel.GetOperatedGroup()
		if dg:IsExists(function(tc) return tc:IsSetCard(0x8df) and tc:IsType(TYPE_PENDULUM) end,1,nil)
			and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(s.monfilter,tp,LOCATION_DECK,0,1,nil,e,tp) and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
			local tc=Duel.SelectMatchingCard(tp,s.monfilter,tp,LOCATION_DECK,0,1,1,nil,e,tp)
			if #tc>0 then
				Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
			end
		end
	end
end
--Once per turn: You can target 1 other card in a Pendulum Zone; this card's Pendulum Scale becomes equal to that target's Pendulum Scale, until the end of this turn.
function s.penfilter(c) return c:IsFaceup() and c:IsType(TYPE_PENDULUM) end
function s.pentg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 local c=e:GetHandler()
 if chkc then return chkc:IsLocation(LOCATION_PZONE) and s.penfilter(chkc) and chkc~=c end
 if chk==0 then return Duel.IsExistingTarget(s.penfilter,tp,LOCATION_PZONE,LOCATION_PZONE,1,c) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
 Duel.SelectTarget(tp,s.penfilter,tp,LOCATION_PZONE,LOCATION_PZONE,1,1,c)
end
function s.penop(e,tp,eg,ep,ev,re,r,rp)
 local c=e:GetHandler()
 local tc=Duel.GetFirstTarget()
 if not c:IsRelateToEffect(e) or not tc or not tc:IsRelateToEffect(e) or not tc:IsFaceup() then return end
 local sc=tc:GetScale()
 local g=Duel.GetMatchingGroup(s.penfilter,tp,LOCATION_PZONE,LOCATION_PZONE,nil)
 for pc in g:Iter() do
  local e1=Effect.CreateEffect(c)
  e1:SetType(EFFECT_TYPE_SINGLE)
  e1:SetCode(EFFECT_CHANGE_LSCALE)
  e1:SetValue(sc)
  e1:SetReset(RESETS_STANDARD_PHASE_END)
  pc:RegisterEffect(e1)
  local e2=e1:Clone() e2:SetCode(EFFECT_CHANGE_RSCALE) pc:RegisterEffect(e2)
 end
end
