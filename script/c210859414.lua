--Fünfroid
local s,id=GetID()
function s.initial_effect(c)
	--Special Summon
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCost(s.spcost)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
    --Excavate
	local e2=Effect.CreateEffect(c)
    e2:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH+CATEGORY_TOGRAVE)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
	e2:SetCode(EVENT_TO_GRAVE)
	e2:SetCountLimit(1,{id,1})
	e2:SetTarget(s.thtg)
	e2:SetOperation(s.thop)
	c:RegisterEffect(e2)
end
s.listed_series={0x16}
function s.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsDiscardable,tp,LOCATION_HAND,0,1,e:GetHandler()) end
	Duel.DiscardHand(tp,Card.IsDiscardable,1,1,REASON_COST+REASON_DISCARD,e:GetHandler())
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
end

function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)>=5 end
 Duel.SetPossibleOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
 Duel.SetPossibleOperationInfo(0,CATEGORY_TOGRAVE,nil,0,tp,LOCATION_DECK)
end
function s.thop(e,tp,eg,ep,ev,re,r,rp)
 if Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)<5 then return end
 Duel.ConfirmDecktop(tp,5)
 local g=Duel.GetDecktopGroup(tp,5)
 local rg=g:Filter(Card.IsSetCard,nil,SET_ROID):Filter(Card.IsAbleToHand,nil)
 Duel.DisableShuffleCheck()
 if #rg>0 then
  local sg=rg
  if not e:GetHandler():IsReason(REASON_BATTLE) then
   Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
   sg=rg:Select(tp,1,1,nil)
  elseif #rg>1 and not Duel.SelectYesNo(tp,aux.Stringid(id,0)) then
   sg=rg:Select(tp,1,1,nil)
  end
  if Duel.SendtoHand(sg,nil,REASON_EFFECT)>0 and Duel.GetOperatedGroup():IsExists(Card.IsLocation,1,nil,LOCATION_HAND) then
   Duel.ConfirmCards(1-tp,Duel.GetOperatedGroup():Filter(Card.IsLocation,nil,LOCATION_HAND))
   local remain=g:Filter(Card.IsLocation,nil,LOCATION_DECK)
   Duel.SendtoGrave(remain,REASON_EFFECT+REASON_REVEAL)
   return
  end
 end
 local remain=g:Filter(Card.IsLocation,nil,LOCATION_DECK)
 if #remain>0 then Duel.MoveToDeckBottom(remain,tp);Duel.SortDeckbottom(tp,tp,#remain) end
end
