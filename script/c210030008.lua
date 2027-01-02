--Corruption of Apophis
local s,id=GetID()
local APOPHIS=0x1c2
local SERKET=0x1c3
local TEMPLE=29762407
local ROYAL=210030003
function s.initial_effect(c)
 local e1=Effect.CreateEffect(c)
 e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
 e1:SetType(EFFECT_TYPE_ACTIVATE)
 e1:SetCode(EVENT_FREE_CHAIN)
 e1:SetCondition(s.condition)
 e1:SetTarget(s.target)
 e1:SetOperation(s.activate)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetCategory(CATEGORY_TOHAND|CATEGORY_SEARCH)
 e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
 e2:SetProperty(EFFECT_FLAG_DELAY)
 e2:SetCode(EVENT_TO_GRAVE)
 e2:SetCountLimit(1,id)
 e2:SetCondition(s.con)
 e2:SetTarget(s.tg)
 e2:SetOperation(s.op)
 c:RegisterEffect(e2)
end
s.listed_names={TEMPLE,ROYAL}
s.listed_series={APOPHIS,SERKET}
function s.condition(e,tp,eg,ep,ev,re,r,rp)
 return Duel.IsExistingMatchingCard(s.fieldcond,tp,LOCATION_ONFIELD,0,1,nil)
end
function s.can(e,tp)
 return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
  and Duel.IsPlayerCanSpecialSummonMonster(tp,id,0x1c301c2,TYPE_MONSTER|TYPE_EFFECT,2500,2000,6,RACE_FAIRY,ATTRIBUTE_EARTH)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return s.can(e,tp) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
function s.activate(e,tp)
 local c=e:GetHandler()
 if not c:IsRelateToEffect(e) or not s.can(e,tp) then return end
 c:AddMonsterAttribute(TYPE_TRAP|TYPE_EFFECT)
 local ok=Duel.SpecialSummonStep(c,0,tp,tp,true,false,POS_FACEUP)
 c:AddMonsterAttributeComplete()
 if ok then
  local e1=Effect.CreateEffect(c)
  e1:SetCategory(CATEGORY_REMOVE|CATEGORY_ATKCHANGE)
  e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
  e1:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
  e1:SetCode(EVENT_TO_GRAVE)
  e1:SetRange(LOCATION_MZONE)
  e1:SetCondition(s.atkcon)
  e1:SetCost(s.atkcost)
  e1:SetTarget(s.atktg)
  e1:SetOperation(s.atkop)
  e1:SetReset(RESET_EVENT|RESETS_STANDARD)
  c:RegisterEffect(e1,true)
 end
 Duel.SpecialSummonComplete()
end
function s.confilter(c,tp)
 return c:IsMonster() and c:IsControler(1-tp) and c:IsLocation(LOCATION_GRAVE) and c:IsAbleToRemove()
end
function s.atkcon(e,tp,eg)
 return eg:IsExists(s.confilter,1,nil,tp)
end
function s.costfilter(c)
 return c:IsTrap() and c:IsAbleToGraveAsCost() and (c:IsFaceup() or c:IsLocation(LOCATION_HAND))
end
function s.atkcost(e,tp,eg,ep,ev,re,r,rp,chk)
 local c=e:GetHandler()
 if chk==0 then return Duel.IsExistingMatchingCard(s.costfilter,tp,LOCATION_HAND|LOCATION_ONFIELD,0,1,c) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
 local cg=Duel.SelectMatchingCard(tp,s.costfilter,tp,LOCATION_HAND|LOCATION_ONFIELD,0,1,1,c)
 Duel.SendtoGrave(cg,REASON_COST)
end
function s.atktg(e,tp,eg,ep,ev,re,r,rp,chk)
 local g=eg:Filter(s.confilter,nil,tp)
 if chk==0 then return #g>0 end
 e:SetLabel((Duel.GetAttacker()==e:GetHandler() and Duel.IsBattlePhase()) and 1 or 0)
 Duel.SetOperationInfo(0,CATEGORY_REMOVE,g,#g,0,0)
end
function s.atkop(e,tp,eg,ep,ev,re,r,rp)
 local c=e:GetHandler()
 local g=eg:Filter(s.confilter,nil,tp)
 if #g==0 or Duel.Remove(g,POS_FACEUP,REASON_EFFECT)==0 then return end
 local og=Duel.GetOperatedGroup():Filter(function(tc) return tc:IsLocation(LOCATION_REMOVED) and tc:IsFaceup() and tc:IsMonster() end,nil)
 if #og==0 or not c:IsRelateToEffect(e) or not c:IsFaceup() then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SELECT)
 local tc=#og==1 and og:GetFirst() or og:Select(tp,1,1,nil):GetFirst()
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_SINGLE)
 e1:SetCode(EFFECT_UPDATE_ATTACK)
 e1:SetValue(math.max(0,tc:GetTextAttack())/2)
 e1:SetReset(RESET_EVENT|RESETS_STANDARD_DISABLE)
 c:RegisterEffect(e1)
 if e:GetLabel()==1 and Duel.GetAttacker()==c and c:CanChainAttack(0) and c:IsRelateToBattle() then
  Duel.ChainAttack()
  local e2=Effect.CreateEffect(c)
  e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
  e2:SetCode(EVENT_DAMAGE_STEP_END)
  e2:SetRange(LOCATION_MZONE)
  e2:SetOperation(function() Duel.ChainAttack() end)
  e2:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_DAMAGE)
  c:RegisterEffect(e2)
 end
end
function s.con(e,tp,eg,ep,ev,re,r,rp)
 local c=e:GetHandler()
 return re and re:IsSpellTrapEffect() and (c:IsReason(REASON_EFFECT) or (c:IsReason(REASON_COST) and re:IsActivated()))
end
function s.thfilter(c,fc)
 return (c:IsCode(TEMPLE,ROYAL) or (fc and c:IsSetCard(SERKET) and c:IsSpell())) and c:IsAbleToHand()
end
function s.fieldcond(c) return c:IsFaceup() and c:IsCode(TEMPLE) end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then
  local fc=Duel.IsExistingMatchingCard(s.fieldcond,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil)
  return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil,fc)
 end
 Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
function s.op(e,tp)
 local fc=Duel.IsExistingMatchingCard(s.fieldcond,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil,fc)
 if #g>0 and Duel.SendtoHand(g,nil,REASON_EFFECT)>0 then Duel.ConfirmCards(1-tp,g) end
end
