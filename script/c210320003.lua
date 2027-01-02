--GEM Burst
local s,id=GetID()
function s.initial_effect(c)
	--Activate
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
    e1:SetCost(s.cost)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
    --Shuffle and destroy
    local e2=Effect.CreateEffect(c)
    e2:SetCategory(CATEGORY_TODECK+CATEGORY_DESTROY+CATEGORY_DAMAGE)
    e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
    e2:SetProperty(EFFECT_FLAG_DELAY)
    e2:SetCode(EVENT_TO_GRAVE)
    e2:SetTarget(s.tg)
    e2:SetOperation(s.op)
    c:RegisterEffect(e2)
end
s.listed_series={0x1034,0x2034}
s.listed_names={210320004,210320005,210320006}
function s.cfilter(c)
	return c:IsCode(210320004,210320005,210320006) and c:IsAbleToRemoveAsCost()
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 local g=Duel.GetMatchingGroup(s.cfilter,tp,LOCATION_GRAVE,0,nil)
 if chk==0 then return g:GetClassCount(Card.GetCode)>=3 end
 local sg=aux.SelectUnselectGroup(g,e,tp,3,3,aux.dncheck,1,tp,HINTMSG_REMOVE)
 Duel.Remove(sg,POS_FACEUP,REASON_COST)
end
function s.filter(c)
	return c:IsSetCard(SET_ULTIMATE_CRYSTAL) and c:IsMonster() and c:IsAbleToHand()
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.filter,tp,LOCATION_DECK|LOCATION_GRAVE,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK|LOCATION_GRAVE)
end
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectMatchingCard(tp,s.filter,tp,LOCATION_DECK|LOCATION_GRAVE,0,1,1,nil)
	if #g>0 then
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,g)
	end
end
function s.tdfilter(c)
	return c:IsFaceup() and c:IsCode(210320004,210320005,210320006) and c:IsAbleToDeck()
end
function s.tffilter(c)
    return c:IsSetCard(SET_CRYSTAL_BEAST) and c:IsMonster() and not c:IsForbidden()
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 local g=Duel.GetMatchingGroup(s.tdfilter,tp,LOCATION_REMOVED,0,nil)
 local st=Duel.GetFieldGroup(tp,LOCATION_SZONE,LOCATION_SZONE)
 if chk==0 then return g:GetClassCount(Card.GetCode)==3 end
 Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,3,tp,LOCATION_REMOVED)
 Duel.SetOperationInfo(0,CATEGORY_DESTROY,st,#st,0,LOCATION_SZONE)
end
function s.op(e,tp,eg,ep,ev,re,r,rp)
 local g=Duel.GetMatchingGroup(s.tdfilter,tp,LOCATION_REMOVED,0,nil)
 if g:GetClassCount(Card.GetCode)~=3 then return end
 local sg=aux.SelectUnselectGroup(g,e,tp,3,3,aux.dncheck,1,tp,HINTMSG_TODECK)
 if #sg~=3 or Duel.SendtoDeck(sg,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)~=3 then return end
 local st=Duel.GetFieldGroup(tp,LOCATION_SZONE,LOCATION_SZONE)
 if #st>0 then Duel.Destroy(st,REASON_EFFECT) end
 local ft=Duel.GetLocationCount(tp,LOCATION_SZONE)
 local mg=Duel.GetMatchingGroup(s.tffilter,tp,LOCATION_HAND|LOCATION_DECK|LOCATION_GRAVE,0,nil)
 if ft<=0 or #mg==0 then return end
 local tg=aux.SelectUnselectGroup(mg,e,tp,1,math.min(ft,mg:GetClassCount(Card.GetCode)),aux.dncheck,1,tp,HINTMSG_TOFIELD)
 local pg=Group.CreateGroup()
 for tc in aux.Next(tg) do
  if Duel.MoveToField(tc,tp,tp,LOCATION_SZONE,POS_FACEUP,true) then
   local ef=Effect.CreateEffect(e:GetHandler())
   ef:SetType(EFFECT_TYPE_SINGLE)
   ef:SetCode(EFFECT_CHANGE_TYPE)
   ef:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
   ef:SetReset(RESET_EVENT|RESETS_STANDARD&~RESET_TURN_SET)
   ef:SetValue(TYPE_SPELL|TYPE_CONTINUOUS)
   tc:RegisterEffect(ef)
   pg:AddCard(tc)
  end
 end
 if #pg==0 then return end
 Duel.RaiseEvent(pg,EVENT_CUSTOM+CARD_CRYSTAL_TREE,e,0,tp,0,0)
 Duel.Damage(1-tp,Duel.GetMatchingGroupCount(aux.FaceupFilter(Card.IsSetCard,SET_CRYSTAL_BEAST),tp,LOCATION_SZONE,0,nil)*500,REASON_EFFECT)
end
