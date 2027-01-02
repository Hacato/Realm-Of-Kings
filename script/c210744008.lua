--ガーディアン・トレジャー
--Guardian Treasure
--scripted by pyrQ
local s,id=GetID()
function s.initial_effect(c)
	--Activate
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SEARCH+CATEGORY_TOHAND)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCost(s.cost)
	e1:SetTarget(s.target)
	e1:SetOperation(s.operation)
	c:RegisterEffect(e1)
	--Draw 2
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_DRAW_COUNT)
	e2:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e2:SetRange(LOCATION_SZONE)
	e2:SetTargetRange(1,0)
	e2:SetValue(2)
	c:RegisterEffect(e2)
	--gain LP
	local e3=Effect.CreateEffect(c)
	e3:SetCategory(CATEGORY_RECOVER)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e3:SetCode(EVENT_BATTLE_DESTROYING)
	e3:SetRange(LOCATION_SZONE)
	e3:SetCondition(s.lpcon)
	e3:SetTarget(s.lptg)
	e3:SetOperation(s.lpop)
	c:RegisterEffect(e3)
end
s.listed_series={0x52}
s.listed_names={id}
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 local g=Duel.GetFieldGroup(tp,LOCATION_HAND,0)
 g:RemoveCard(e:GetHandler())
 if chk==0 then return #g>0 and g:FilterCount(Card.IsDiscardable,nil)==#g end
 Duel.SendtoGrave(g,REASON_COST|REASON_DISCARD)
end
function s.thfilter1(c)
	return c:IsSetCard(0x52) and c:IsAbleToHand() and not c:IsCode(id)
end
function s.thfilter2(c)
	return c:IsType(TYPE_SPELL) and c:IsType(TYPE_EQUIP) and c:IsAbleToHand()
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	local g1=Duel.GetMatchingGroup(s.thfilter1,tp,LOCATION_DECK,0,nil)
	local g2=Duel.GetMatchingGroup(s.thfilter2,tp,LOCATION_DECK,0,nil)
	g1:Merge(g2)
	if chk==0 then return aux.SelectUnselectGroup(g1,e,tp,2,2,s.rescon,0,tp,HINTMSG_ATOHAND,nil,nil) end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,2,tp,LOCATION_DECK)
end
function s.rescon(sg,e,tp,mg)
	if #sg~=2 then return false end
 for tc in sg:Iter() do
  if s.thfilter1(tc) and sg:IsExists(s.thfilter2,1,tc) then return true end
 end
 return false
end
function s.operation(e,tp,eg,ep,ev,re,r,rp)
	if not e:GetHandler():IsRelateToEffect(e) then return end
	local g1=Duel.GetMatchingGroup(s.thfilter1,tp,LOCATION_DECK,0,nil)
	local g2=Duel.GetMatchingGroup(s.thfilter2,tp,LOCATION_DECK,0,nil)
	g1:Merge(g2)
	if aux.SelectUnselectGroup(g1,e,tp,2,2,s.rescon,0) then
		local g=aux.SelectUnselectGroup(g1,e,tp,2,2,s.rescon,1,tp,HINTMSG_ATOHAND,nil,nil)
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,g)
	end
end
function s.lpcfilter(c,tp)
 local bc=c:GetBattleTarget()
 return c:IsFaceup() and c:IsSetCard(SET_GUARDIAN) and c:IsControler(tp)
  and bc and (bc:IsPreviousControler(1-tp) or bc:IsControler(1-tp))
end
function s.lpcon(e,tp,eg)
 return eg:IsExists(s.lpcfilter,1,nil,tp)
end
function s.lptg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
 local amount=0
 for tc in eg:Filter(s.lpcfilter,nil,tp):Iter() do
  local bc=tc:GetBattleTarget()
  if bc then amount=amount+math.max(0,bc:GetBaseAttack()) end
 end
 Duel.SetTargetPlayer(tp)
 Duel.SetTargetParam(amount)
 Duel.SetOperationInfo(0,CATEGORY_RECOVER,nil,0,tp,amount)
end
function s.lpop(e,tp)
 if not e:GetHandler():IsRelateToEffect(e) then return end
 local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
 if d>0 then Duel.Recover(p,d,REASON_EFFECT) end
end
