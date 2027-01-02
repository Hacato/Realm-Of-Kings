--Megaroid's City Night Lights
local s,id=GetID()
function s.initial_effect(c)
	--Activate
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_ACTIVATE)
	e0:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e0)
	--Draw 1 when a "Roid" is destroyed
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_DRAW)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_DESTROYED)
	e1:SetRange(LOCATION_SZONE)
	e1:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_DAMAGE_STEP)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.drcon)
	e1:SetCost(s.drcost)
	e1:SetTarget(s.drtg)
	e1:SetOperation(s.drop)
	c:RegisterEffect(e1)
	--GY effect: Allow "Super Vehicroid Connection Zone" to summon any Roid Fusion
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,{id,1})
	e2:SetCost(aux.bfgcost)
	e2:SetOperation(s.connop)
	c:RegisterEffect(e2)
end

function s.cfilter(c,tp)
	return c:IsSetCard(0x16) and c:IsMonster()
end
function s.drcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(s.cfilter,1,nil,tp)
end
function s.costfilter(c,tp) return c:IsMonster() and c:IsSetCard(0x16) and c:IsAbleToDeckAsCost() and (Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)>0 or not c:IsType(TYPE_EXTRA)) end
function s.drcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.costfilter,tp,LOCATION_GRAVE,0,1,nil,tp) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
	local g=Duel.SelectMatchingCard(tp,s.costfilter,tp,LOCATION_GRAVE,0,1,1,nil,tp)
	Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_COST)
end
function s.drtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsPlayerCanDraw(tp) end
	Duel.SetTargetPlayer(tp)
	Duel.SetTargetParam(1)
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
function s.drop(e,tp,eg,ep,ev,re,r,rp)
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	Duel.Draw(p,d,REASON_EFFECT)
end

s.listed_series={SET_ROID}
s.listed_names={23299957}
function s.connop(e,tp)
 Duel.RegisterFlagEffect(tp,id,RESET_PHASE|PHASE_END,0,1)
 local e1=Effect.CreateEffect(e:GetHandler())
 e1:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
 e1:SetCode(EVENT_ADJUST)
 e1:SetOperation(s.vczop)
 e1:SetReset(RESET_PHASE|PHASE_END)
 Duel.RegisterEffect(e1,tp)
 s.vczop(e1,tp)
end
function s.vczop(e,tp)
 if Duel.GetFlagEffect(tp,id)==0 then return end
 local g=Duel.GetMatchingGroup(Card.IsCode,tp,LOCATION_ALL,0,nil,23299957)
 for tc in aux.Next(g) do
  if tc:GetFlagEffect(id)==0 then
   tc:RegisterFlagEffect(id,RESET_PHASE|PHASE_END,0,1)
   local ae=Fusion.CreateSummonEff(tc,aux.FilterBoolFunction(Card.IsSetCard,SET_ROID),nil,nil,nil,nil,tc:GetMetatable().stage2)
   ae:SetCondition(function(e,p) return Duel.GetFlagEffect(p,id)>0 end)
   ae:SetReset(RESET_PHASE|PHASE_END)
   tc:RegisterEffect(ae)
  end
 end
end
