--Sniper Barrel Dragon
local s,id=GetID()
Duel.LoadScript("dark-machine-coin.lua")
function s.initial_effect(c)
	--Fusion Procedure
	c:EnableReviveLimit()
	Fusion.AddProcMix(c,true,true,76728962,s.ffilter)
    --Search
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_TOGRAVE)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
 e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.thcon)
	e1:SetTarget(s.thtg)
	e1:SetOperation(s.thop)
	c:RegisterEffect(e1)
    --Toss
    local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCategory(CATEGORY_COIN)
    e2:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
	e2:SetCode(EVENT_CHAINING)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,{id,1})
	e2:SetCondition(s.con)
	e2:SetTarget(s.tg)
	e2:SetOperation(s.op)
	c:RegisterEffect(e2)
    --special summon
	local e3=Effect.CreateEffect(c)
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetCode(EVENT_TO_GRAVE)
	e3:SetCountLimit(1,{id,2})
	e3:SetOperation(s.spop)
	c:RegisterEffect(e3)
	if not GhostBelleTable then GhostBelleTable={} end
	table.insert(GhostBelleTable,e3)
end
s.toss_coin=true
s.listed_names={76728962,49511705}
function s.ffilter(c,fc,sumtype,tp)
	return c:IsAttribute(ATTRIBUTE_DARK) and c:IsRace(RACE_MACHINE,fc,sumtype,tp) and c:HasLevel() and c:IsLevelBelow(7)
end
function s.thcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_FUSION)
end
function s.canact(c,tp)
 local te=c:GetActivateEffect()
 return te and te:IsActivatable(tp,true,true) and Duel.GetLocationCount(tp,LOCATION_SZONE)>0
end
function s.thfilter(c,tp)
 return c:IsCode(49511705) and (c:IsAbleToGrave() or s.canact(c,tp))
end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil,tp) end
 Duel.SetPossibleOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_DECK)
end
function s.thop(e,tp,eg,ep,ev,re,r,rp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOFIELD)
 local tc=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil,tp):GetFirst()
 if not tc then return end
 local b1,b2=s.canact(tc,tp),tc:IsAbleToGrave()
 local choice=b1 and (not b2 or Duel.SelectOption(tp,aux.Stringid(id,1),aux.Stringid(id,2))==0)
 if not choice then
  if b2 then Duel.SendtoGrave(tc,REASON_EFFECT) end
  return
 end
 if Duel.MoveToField(tc,tp,tp,LOCATION_SZONE,POS_FACEDOWN,true) then
  local e1=Effect.CreateEffect(e:GetHandler())
  e1:SetType(EFFECT_TYPE_SINGLE)
  e1:SetCode(EFFECT_TRAP_ACT_IN_SET_TURN)
  e1:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
  e1:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END)
  tc:RegisterEffect(e1)
  local ce=Effect.CreateEffect(e:GetHandler())
  ce:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
  ce:SetCode(EVENT_CHAIN_END)
  ce:SetLabelObject(tc)
  ce:SetLabel(tc:GetFieldID())
  ce:SetOperation(s.activate)
  Duel.RegisterEffect(ce,tp)
 end
end
function s.activate(e,tp)
 local tc=e:GetLabelObject()
 e:Reset()
 if not tc:IsLocation(LOCATION_SZONE) or tc:IsFaceup() or tc:GetFieldID()~=e:GetLabel() then return end
 local te=tc:GetActivateEffect()
 if te and te:IsActivatable(tp) then Duel.Activate(te) end
end
function s.con(e,tp,eg,ep,ev,re,r,rp,chk)
	return re:IsActiveType(TYPE_MONSTER) and rp~=tp
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.SetOperationInfo(0,CATEGORY_COIN,nil,0,tp,3)
end
function s.op(e,tp,eg,ep,ev,re,r,rp)
	local ct=DarkMachine.Heads(DarkMachine.Coin(e,tp,3,false,false))
	if ct==0 then return end
	if ct>=1 then
        Duel.NegateActivation(ev)
    end
    local g=Duel.GetMatchingGroup(Card.IsFaceup,tp,0,LOCATION_ONFIELD,nil)
    if ct>=2 and #g>0 then
        local sg=g:Select(tp,1,1,nil)
        Duel.HintSelection(sg)
        Duel.Destroy(sg,REASON_EFFECT)
    end
    local g=Duel.GetFieldGroup(tp,0,LOCATION_HAND)
    if ct==3 and #g>0 then
        local sg=g:RandomSelect(tp,1)
        Duel.SendtoGrave(sg,REASON_EFFECT)
    end
end
function s.spop(e,tp,eg,ep,ev,re,r,rp)
 local e1=Effect.CreateEffect(e:GetHandler())
 e1:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
 e1:SetCode(EVENT_PHASE|PHASE_BATTLE_START)
 e1:SetCountLimit(1)
 e1:SetOperation(s.spop1)
 Duel.RegisterEffect(e1,tp)
end
function s.filter(c,e,tp)
 return c:IsAttribute(ATTRIBUTE_DARK) and c:IsRace(RACE_MACHINE) and c:HasLevel() and c:IsLevelBelow(8)
  and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.spop1(e,tp)
 e:Reset()
 if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.filter),tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
 if #g>0 then Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP) end
end
