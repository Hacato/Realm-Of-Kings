--Cataclysmic End that Defines CREATION
local s,id=GetID()
local SET=0x8df
function s.initial_effect(c)
 Duel.AddCustomActivityCounter(id,ACTIVITY_SPSUMMON,s.xyzfilter)
 local e1=Effect.CreateEffect(c)
 e1:SetCategory(CATEGORY_DESTROY)
 e1:SetType(EFFECT_TYPE_ACTIVATE)
 e1:SetCode(EVENT_FREE_CHAIN)
 e1:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
 e1:SetCost(s.cost)
 e1:SetTarget(s.tg)
 e1:SetOperation(s.op)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetCategory(CATEGORY_DRAW+CATEGORY_TODECK+CATEGORY_DAMAGE)
 e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
 e2:SetProperty(EFFECT_FLAG_DELAY)
 e2:SetCode(EVENT_REMOVE)
 e2:SetCountLimit(1,{id,1})
 e2:SetTarget(s.drtg)
 e2:SetOperation(s.drop)
 c:RegisterEffect(e2)
end
function s.xyzfilter(c)
 return c:IsType(TYPE_XYZ) and c:IsSetCard(SET)
end
function s.pfilter(c)
 return c:IsSetCard(SET) and c:IsType(TYPE_PENDULUM) and (c:IsLocation(LOCATION_GRAVE) or c:IsFaceup())
end
function s.exfilter(c)
 return c:IsType(TYPE_PENDULUM) and c:IsFaceup()
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 local g=Duel.GetFieldGroup(tp,LOCATION_PZONE,LOCATION_PZONE)
 if chk==0 then
  if Duel.GetCustomActivityCount(id,tp,ACTIVITY_SPSUMMON)>0 or #g==0 or g:FilterCount(Card.IsDestructable,nil)~=#g then return false end
  local mg=Duel.GetMatchingGroup(s.pfilter,tp,LOCATION_GRAVE|LOCATION_EXTRA,0,nil)
  mg:Merge(g:Filter(function(c) return c:IsControler(tp) and s.pfilter(c) end,nil))
  local ct=Duel.GetMatchingGroupCount(s.exfilter,tp,LOCATION_EXTRA,0,nil)+g:FilterCount(function(tc) return tc:IsControler(tp) and tc:IsType(TYPE_PENDULUM) end,nil)
  local dg=Duel.GetMatchingGroup(Card.IsDestructable,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,e:GetHandler())
  dg:Sub(g)
  return #mg>=4 and ct>0 and #dg>=ct
 end
 Duel.Destroy(g,REASON_COST)
 local e1=Effect.CreateEffect(e:GetHandler())
 e1:SetType(EFFECT_TYPE_FIELD)
 e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
 e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_OATH)
 e1:SetTargetRange(1,0)
 e1:SetTarget(function(e,c) return not s.xyzfilter(c) end)
 e1:SetReset(RESET_PHASE|PHASE_END)
 Duel.RegisterEffect(e1,tp)
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetFieldGroupCount(tp,LOCATION_ONFIELD,LOCATION_ONFIELD)>1 end
 local ct=Duel.GetMatchingGroupCount(s.exfilter,tp,LOCATION_EXTRA,0,nil)
 Duel.SetOperationInfo(0,CATEGORY_DESTROY,nil,ct,PLAYER_ALL,LOCATION_ONFIELD)
end
function s.op(e,tp)
 local ct=Duel.GetMatchingGroupCount(s.exfilter,tp,LOCATION_EXTRA,0,nil)
 local g=Duel.GetMatchingGroup(Card.IsDestructable,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,e:GetHandler())
 if ct==0 or #g<ct then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
 if Duel.Destroy(g:Select(tp,ct,ct,nil),REASON_EFFECT)~=ct then return end
 local mg=Duel.GetMatchingGroup(s.pfilter,tp,LOCATION_EXTRA|LOCATION_GRAVE,0,nil)
 if #mg<4 then return end
 for p=0,1 do
  if Duel.GetFieldCard(p,LOCATION_PZONE,0) or Duel.GetFieldCard(p,LOCATION_PZONE,1) then return end
 end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOFIELD)
 local sg=mg:Select(tp,4,4,nil)
 for p=tp,1-tp,(tp==0 and 1 or -1) do
  for i=1,2 do
   Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOFIELD)
   local tc=sg:Select(tp,1,1,nil):GetFirst()
   sg:RemoveCard(tc)
   Duel.MoveToField(tc,tp,p,LOCATION_PZONE,POS_FACEUP,true)
  end
 end
end
function s.tdfilter(c)
 return s.pfilter(c) and c:IsAbleToDeck()
end
function s.drtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsPlayerCanDraw(tp,1) end
 Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
function s.drop(e,tp)
 local c=e:GetHandler()
 if Duel.Draw(tp,1,REASON_EFFECT)==0 or not c:IsRelateToEffect(e) or Duel.SendtoDeck(c,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)==0 then return end
 local n=Duel.GetMatchingGroupCount(Card.IsType,tp,LOCATION_MZONE,LOCATION_MZONE,nil,TYPE_XYZ)
 if n>0 and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then Duel.Damage(1-tp,n*300,REASON_EFFECT) end
 if Duel.IsExistingMatchingCard(s.tdfilter,tp,LOCATION_GRAVE|LOCATION_EXTRA,0,1,nil) then
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
  Duel.SendtoDeck(Duel.SelectMatchingCard(tp,s.tdfilter,tp,LOCATION_GRAVE|LOCATION_EXTRA,0,1,1,nil),nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
 end
end
