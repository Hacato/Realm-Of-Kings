--Black Luster Soldier - Shadow Sentinel
local s,id=GetID()
function s.initial_effect(c)
	c:EnableReviveLimit()
 aux.GlobalCheck(s,function()
  local e0=Effect.CreateEffect(c)
  e0:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
  e0:SetCode(EVENT_ADJUST)
  e0:SetOperation(s.ritual_adjust)
  Duel.RegisterEffect(e0,0)
 end)
	--Cannot be destroyed by battle
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
	e1:SetValue(1)
	c:RegisterEffect(e1)
	--Once per turn: Target 1 card; banish it
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))
	e2:SetCategory(CATEGORY_REMOVE)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetCountLimit(1)
	e2:SetTarget(s.rmtg)
	e2:SetOperation(s.rmop)
	c:RegisterEffect(e2)
	--If card(s) banished by effect of "Black Luster" or "Chaos" monster: Add 1 banished LIGHT/DARK to hand
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))
	e3:SetCategory(CATEGORY_TOHAND)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_REMOVE)
	e3:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_DAMAGE_STEP)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1,id)
	e3:SetCondition(s.thcon)
	e3:SetTarget(s.thtg)
	e3:SetOperation(s.thop)
	c:RegisterEffect(e3)
end
function s.rmtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsOnField() and chkc:IsAbleToRemove() end
	if chk==0 then return Duel.IsExistingTarget(Card.IsAbleToRemove,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
	local g=Duel.SelectTarget(tp,Card.IsAbleToRemove,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,1,nil)
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,g,1,0,0)
end
function s.rmop(e,tp,eg,ep,ev,re,r,rp)
	local tc=Duel.GetFirstTarget()
	if tc and tc:IsRelateToEffect(e) then
		Duel.Remove(tc,POS_FACEUP,REASON_EFFECT)
	end
end

function s.thcon(e,tp,eg,ep,ev,re,r,rp)
	return re and re:IsMonsterEffect() and re:GetHandler():IsSetCard(SET_CHAOS) and r&REASON_EFFECT~=0
end
function s.thfilter(c)
	return c:IsMonster() and (c:IsAttribute(ATTRIBUTE_LIGHT) or c:IsAttribute(ATTRIBUTE_DARK)) and c:IsFaceup() and c:IsAbleToHand()
end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_REMOVED,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_REMOVED)
end
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
    local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_REMOVED,0,1,1,nil)
    Duel.SendtoHand(g,nil,REASON_EFFECT)
    Duel.ConfirmCards(1-tp,g)
end

s.listed_series={SET_BLACK_LUSTER_SOLDIER,SET_CHAOS}
s.listed_names={55761792,14094090,45948430}
-- Stock Black Luster Ritual names only its canonical Ritual; add a native,
-- card-local second activation option only for Shadow Sentinel.
function s.ritual_adjust(e,tp)
 for p=0,1 do
  if Duel.IsExistingMatchingCard(Card.IsCode,p,LOCATION_HAND,0,1,nil,id) then
   local g=Duel.GetMatchingGroup(Card.IsCode,p,LOCATION_HAND|LOCATION_SZONE,0,nil,55761792)
   for tc in aux.Next(g) do
    if tc:GetFlagEffect(id)==0 then
     tc:RegisterFlagEffect(id,0,0,1)
     local ae=Ritual.CreateProc({handler=tc,lvtype=RITPROC_GREATER,filter=aux.FilterBoolFunction(Card.IsCode,id),lv=8})
     tc:RegisterEffect(ae)
    end
   end
  end
 end
end