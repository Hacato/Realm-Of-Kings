--Die Master
local s,id=GetID()
function s.initial_effect(c)
	--Search
	local e1=Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,id)
	e1:SetCost(s.thcost)
	e1:SetTarget(s.thtg)
	e1:SetOperation(s.thop)
	c:RegisterEffect(e1)
    --Roll
    local e2=Effect.CreateEffect(c)
    e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_DICE)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,{id,1})
    e2:SetCost(s.cost)
	e2:SetTarget(s.target)
	e2:SetOperation(s.operation)
	c:RegisterEffect(e2)
end
s.roll_dice=true
s.listed_names={210443010,11808215}
function s.tgfilter(c)
    return c.roll_dice and c:IsAbleToGraveAsCost() and Duel.IsExistingMatchingCard(s.thfilter,c:GetControler(),LOCATION_DECK,0,1,c)
end
function s.thcost(e,tp,eg,ep,ev,re,r,rp,chk)
 local fc=(Duel.IsEnvironment(210443010) or Duel.IsEnvironment(11808215)) and Duel.IsExistingMatchingCard(s.tgfilter,tp,LOCATION_DECK,0,1,nil)
 local dc=Duel.IsExistingMatchingCard(Card.IsDiscardable,tp,LOCATION_HAND,0,1,nil)
 if chk==0 then return fc or dc end
 if fc and (not dc or Duel.SelectYesNo(tp,aux.Stringid(id,2))) then
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
  Duel.SendtoGrave(Duel.SelectMatchingCard(tp,s.tgfilter,tp,LOCATION_DECK,0,1,1,nil),REASON_COST)
 else Duel.DiscardHand(tp,Card.IsDiscardable,1,1,REASON_COST+REASON_DISCARD) end
end
function s.thfilter(c)
	return (c:IsCode(210443010,11808215) or (c:IsMonster() and c.roll_dice and not c:IsCode(id))) and c:IsAbleToHand()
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
function s.cfilter(c)
	return c.roll_dice and not c:IsPublic()
end
function s.filter(c,e,tp)
	return c:IsType(TYPE_MONSTER) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_HAND,0,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONFIRM)
	local g=Duel.SelectMatchingCard(tp,s.cfilter,tp,LOCATION_HAND,0,1,254,nil)
	Duel.ConfirmCards(1-tp,g)
	Duel.ShuffleHand(tp)
	e:SetLabel(#g)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
    local ct=e:GetLabel()
	if chk==0 then return true end
 Duel.SetOperationInfo(0,CATEGORY_DICE,nil,0,tp,ct+1)
end
function s.operation(e,tp,eg,ep,ev,re,r,rp)
 local seen={}
 local dup=false
 for _,d in ipairs({Duel.TossDice(tp,e:GetLabel()+1)}) do
  if seen[d] then dup=true end
  seen[d]=true
 end
 if not dup or Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
 local g=Duel.GetMatchingGroup(s.filter,tp,LOCATION_HAND,0,nil,e,tp)
 if #g>0 and Duel.SelectYesNo(tp,aux.Stringid(id,3)) then
  Duel.BreakEffect()
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
  Duel.SpecialSummon(g:Select(tp,1,1,nil),0,tp,tp,false,false,POS_FACEUP)
 end
end
