--Lavatos The ThunderLord Of The Dovakin
local s,id=GetID()
function s.initial_effect(c)
	-- Ritual: handled by your Ritual Spell (900000055). Don't call aux ritual helpers here.
	c:EnableReviveLimit()
	s.listed_names={900000055}
	s.listed_series={0x2411}

	-- Cannot be targeted by opponent's card effects
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET)
	e1:SetValue(aux.tgoval)
	c:RegisterEffect(e1)

	-- Once per turn: send 1 Dovakin Extra Deck monster to GY; gain its ATK until end of next turn
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))
	e2:SetCategory(CATEGORY_TOGRAVE+CATEGORY_ATKCHANGE)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,id)
	e2:SetTarget(s.atktg)
	e2:SetOperation(s.atkop)
	c:RegisterEffect(e2)

	-- Once per turn (Quick): when opponent activates an effect that would destroy/banish/send your field card(s),
	-- banish a Dovakin monster from your Deck; the opponent's effect becomes a search for YOUR Dovakin card.
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))
	e3:SetCategory(CATEGORY_REMOVE+CATEGORY_TOHAND)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_CHAINING)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1,id+100)
	e3:SetCondition(s.chcon)
	e3:SetCost(s.chcost)
	e3:SetTarget(s.chtg)
	e3:SetOperation(s.chop)
	c:RegisterEffect(e3)
end

-- filter: Extra Deck Dovakin monsters to send to GY for ATK gain
function s.atkfilter(c)
	return c:IsSetCard(0x2411) and c:IsMonster() and c:IsAbleToGrave()
end
function s.atktg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.atkfilter,tp,LOCATION_EXTRA,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_EXTRA)
end
function s.atkop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c or not c:IsRelateToEffect(e) then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
	local g=Duel.SelectMatchingCard(tp,s.atkfilter,tp,LOCATION_EXTRA,0,1,1,nil)
	if #g==0 then return end
	if Duel.SendtoGrave(g,REASON_EFFECT)>0 and g:GetFirst():IsLocation(LOCATION_GRAVE) then
		local atk=g:GetFirst():GetBaseAttack() or 0
		if atk<0 then atk=0 end
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetValue(atk)
		-- lasts until the end of the next turn
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,2)
		c:RegisterEffect(e1)
	end
end

-- Only effects which are actually going to remove a controlled field card.
function s.threat(c,tp)
 return c:IsControler(tp) and c:IsOnField()
end
function s.chcon(e,tp,eg,ep,ev,re,r,rp)
 if rp~=1-tp then return false end
 for _,cat in ipairs({CATEGORY_DESTROY,CATEGORY_REMOVE,CATEGORY_TOGRAVE}) do
  for _,getinfo in ipairs({Duel.GetOperationInfo,Duel.GetPossibleOperationInfo}) do
   local ex,g,count,p,loc=getinfo(ev,cat)
   if ex then
    if g and g:IsExists(s.threat,1,nil,tp) then return true end
    if not g and loc and (loc&LOCATION_ONFIELD)~=0 and (p==tp or p==PLAYER_ALL)
     and Duel.IsExistingMatchingCard(aux.TRUE,tp,loc&LOCATION_ONFIELD,0,1,nil) then return true end
   end
  end
 end
 return false
end
function s.costfilter(c)
 return c:IsSetCard(0x2411) and c:IsMonster() and c:IsAbleToRemoveAsCost()
end
function s.thfilter(c)
 return c:IsSetCard(0x2411) and c:IsAbleToHand()
end
function s.chcost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.costfilter,tp,LOCATION_DECK,0,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
 Duel.Remove(Duel.SelectMatchingCard(tp,s.costfilter,tp,LOCATION_DECK,0,1,1,nil),POS_FACEUP,REASON_COST)
end
function s.chtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
end
function s.chop(e,tp,eg,ep,ev,re,r,rp)
 Duel.ChangeTargetCard(ev,Group.CreateGroup())
 Duel.ChangeChainOperation(ev,s.repop)
end
-- tp here is the original effect's player, so their opponent is Lavatos's controller.
function s.repop(e,tp,eg,ep,ev,re,r,rp)
 local p=1-tp
 if not Duel.IsExistingMatchingCard(s.thfilter,p,LOCATION_DECK,0,1,nil) then return end
 Duel.Hint(HINT_SELECTMSG,p,HINTMSG_ATOHAND)
 local g=Duel.SelectMatchingCard(p,s.thfilter,p,LOCATION_DECK,0,1,1,nil)
 if #g>0 and Duel.SendtoHand(g,nil,REASON_EFFECT)>0 then Duel.ConfirmCards(tp,g) end
end
