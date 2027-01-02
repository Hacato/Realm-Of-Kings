-- Compatibility for the 2019/2021 MSMM support. The older five heroines
-- predate the "Magical Girl" naming convention but are the same Level 5 Ritual group.
MSMM_LATER=MSMM_LATER or {}
local M=MSMM_LATER
M.SET=0x995
function M.ritual(c) return c:IsSetCard(M.SET) and c:GetOriginalType()&(TYPE_MONSTER|TYPE_RITUAL)==(TYPE_MONSTER|TYPE_RITUAL) end
function M.girl(c) return M.ritual(c) and c:GetOriginalLevel()==5 end
function M.sgirl(c) return c:IsFaceup() and M.girl(c) end
function M.girlmonster(c) return c:IsFaceup() and c:IsMonster() and M.girl(c) end
function M.witch(c) return c:IsSetCard(0x2995) end
function M.ritualspell(c) return c:IsSetCard(M.SET) and c:IsType(TYPE_SPELL) and c:IsType(TYPE_RITUAL) and c:IsAbleToHand() end
function M.search(tp,g)
 if #g==0 then return false end
 if Duel.SendtoHand(g,nil,REASON_EFFECT)>0 then Duel.ConfirmCards(1-tp,g) return true end
 return false
end
function M.place(e,tp,c)
 if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 or c:IsForbidden() or not Duel.MoveToField(c,tp,tp,LOCATION_SZONE,POS_FACEUP,true) then return false end
 M.continuous(e,tp,c)
 return true
end
function M.continuous(e,tp,c)
 local e1=Effect.CreateEffect(e:GetHandler())
 e1:SetType(EFFECT_TYPE_SINGLE)
 e1:SetCode(EFFECT_CHANGE_TYPE)
 e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
 e1:SetValue(TYPE_SPELL|TYPE_CONTINUOUS)
 e1:SetReset(RESET_EVENT|RESETS_STANDARD)
 c:RegisterEffect(e1)
 Duel.RaiseEvent(c,EVENT_CUSTOM+99950150,e,0,tp,0,0)
end
function M.canplace(c) return M.girl(c) and not c:IsForbidden() end
function M.discard(c,id)
 c:EnableReviveLimit()
 local e=Effect.CreateEffect(c)
 e:SetDescription(aux.Stringid(id,0))
 e:SetCategory(CATEGORY_TOHAND|CATEGORY_SEARCH)
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetRange(LOCATION_HAND)
 e:SetCost(function(e,tp,eg,ep,ev,re,r,rp,chk) local c=e:GetHandler() if chk==0 then return c:IsDiscardable() end Duel.SendtoGrave(c,REASON_COST|REASON_DISCARD) end)
 e:SetTarget(function(e,tp,eg,ep,ev,re,r,rp,chk)
  if chk==0 then return Duel.IsExistingMatchingCard(M.ritualspell,tp,LOCATION_DECK,0,1,nil) end
  Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
 end)
 e:SetOperation(function(e,tp) Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND);M.search(tp,Duel.SelectMatchingCard(tp,M.ritualspell,tp,LOCATION_DECK,0,1,1,nil)) end)
 c:RegisterEffect(e)
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,2))
 e2:SetType(EFFECT_TYPE_SINGLE)
 e2:SetCode(EFFECT_TO_GRAVE_REDIRECT_CB)
 e2:SetProperty(EFFECT_FLAG_UNCOPYABLE)
 e2:SetCondition(function(e) local c=e:GetHandler();return c:IsFaceup() and c:IsLocation(LOCATION_MZONE) and c:IsReason(REASON_DESTROY) end)
 e2:SetOperation(function(e,tp) M.continuous(e,tp,e:GetHandler()) end)
 c:RegisterEffect(e2)
end
function M.iroha_targets(c,tp)
 return c:IsFaceup() and c:IsControler(tp) and c:IsLocation(LOCATION_MZONE) and M.ritual(c)
end
function M.iroha_condition(e,tp,eg,ep,ev,re,r,rp)
 local g=Duel.GetChainInfo(ev,CHAININFO_TARGET_CARDS)
 return rp==1-tp and re:IsHasProperty(EFFECT_FLAG_CARD_TARGET) and g and g:IsExists(M.iroha_targets,1,nil,tp)
end
function M.iroha_target(e,tp,eg,ep,ev,re,r,rp,chk)
 local g=Duel.GetChainInfo(ev,CHAININFO_TARGET_CARDS)
 if chk==0 then return g and g:IsExists(M.iroha_targets,1,nil,tp) end
 local sg=g:Filter(M.iroha_targets,nil,tp)
 local tc=#sg==1 and sg:GetFirst() or sg:Select(tp,1,1,nil):GetFirst()
 Duel.SetTargetCard(tc)
end
function M.iroha_op(e,tp)
 if not e:GetHandler():IsRelateToEffect(e) then return end
 local tc=Duel.GetFirstTarget()
 if not tc or not tc:IsRelateToEffect(e) or not M.iroha_targets(tc,tp) then return end
 local e1=Effect.CreateEffect(e:GetHandler())
 e1:SetType(EFFECT_TYPE_SINGLE)
 e1:SetCode(EFFECT_IMMUNE_EFFECT)
 e1:SetValue(function(e,re) return re:GetOwner()~=e:GetHandler() end)
 e1:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END)
 tc:RegisterEffect(e1)
 Duel.Recover(tp,math.max(0,math.floor(tc:GetBaseAttack()/2)),REASON_EFFECT)
end
function M.girl_destroyed(c,tp)
 return M.girl(c) and c:IsReason(REASON_BATTLE|REASON_EFFECT) and c:IsPreviousLocation(LOCATION_MZONE) and c:IsPreviousPosition(POS_FACEUP) and c:GetPreviousControler()==tp
end
function M.witch_search(c) return M.witch(c) and c:IsAbleToHand() end
function M.nagisa_target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(M.witch_search,tp,LOCATION_DECK,0,1,nil) end
 Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
function M.nagisa_op(e,tp)
 if not e:GetHandler():IsRelateToEffect(e) then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 M.search(tp,Duel.SelectMatchingCard(tp,M.witch_search,tp,LOCATION_DECK,0,1,1,nil))
end
function M.copy_spell(c,code)
 local e=Effect.CreateEffect(c)
 e:SetRange(LOCATION_SZONE)
 e:SetReset(RESET_EVENT|RESETS_STANDARD)
 if code==99950350 then
  e:SetDescription(aux.Stringid(code,3))
  e:SetCategory(CATEGORY_RECOVER)
  e:SetType(EFFECT_TYPE_QUICK_O)
  e:SetCode(EVENT_CHAINING)
  e:SetCountLimit(1)
  e:SetCondition(M.iroha_condition)
  e:SetTarget(M.iroha_target)
  e:SetOperation(M.iroha_op)
 elseif code==99950360 then
  e:SetType(EFFECT_TYPE_FIELD)
  e:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
  e:SetCode(EFFECT_REFLECT_BATTLE_DAMAGE)
  e:SetTargetRange(1,0)
  e:SetCondition(function(e)
   local tp=e:GetHandlerPlayer()
   local a,b=Duel.GetAttacker(),Duel.GetAttackTarget()
   return (a and a:IsControler(tp) and M.ritual(a)) or (b and b:IsControler(tp) and M.ritual(b))
  end)
 elseif code==99950380 then
  e:SetDescription(aux.Stringid(code,3))
  e:SetCategory(CATEGORY_TOHAND|CATEGORY_SEARCH)
  e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_O)
  e:SetCode(EVENT_DESTROYED)
  e:SetProperty(EFFECT_FLAG_DELAY|EFFECT_FLAG_DAMAGE_STEP)
  e:SetCountLimit(1,code)
  e:SetCondition(function(e,tp,eg) return eg:IsExists(M.girl_destroyed,1,nil,tp) end)
  e:SetTarget(M.nagisa_target)
  e:SetOperation(M.nagisa_op)
 else return end
 if c:GetOriginalCode()==code then
  local old=e:GetCondition()
  e:SetCondition(function(e,tp,eg,ep,ev,re,r,rp) return e:GetHandler():IsType(TYPE_CONTINUOUS) and (not old or old(e,tp,eg,ep,ev,re,r,rp)) end)
 end
 c:RegisterEffect(e)
end
