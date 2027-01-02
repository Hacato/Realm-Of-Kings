local s,id=GetID()
s.roll_dice=true
s.listed_names={210644014}
function s.initial_effect(c)
 c:EnableReviveLimit()
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_QUICK_O) e:SetCode(EVENT_CHAINING) e:SetRange(LOCATION_MZONE)
 e:SetProperty(EFFECT_FLAG_NO_TURN_RESET) e:SetCountLimit(1)
 e:SetCondition(s.cond) e:SetCost(s.cost) e:SetTarget(s.tg) e:SetOperation(s.op)
 c:RegisterEffect(e)
 local e2=Effect.CreateEffect(c)
 e2:SetType(EFFECT_TYPE_QUICK_O) e2:SetCode(EVENT_FREE_CHAIN) e2:SetRange(LOCATION_MZONE)
 e2:SetCategory(CATEGORY_DICE|CATEGORY_REMOVE|CATEGORY_DESTROY)
 e2:SetCountLimit(1,id) e2:SetTarget(s.rolltg) e2:SetOperation(s.rollop)
 c:RegisterEffect(e2)
end
function s.cond(e,tp,eg,ep,ev,re,r,rp)
 return Duel.GetOperationInfo(ev,CATEGORY_DICE)
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 local lp=math.floor(Duel.GetLP(tp)/2)
 if chk==0 then return Duel.CheckLPCost(tp,lp) end
 Duel.PayLPCost(tp,lp)
end
function s.chainlimit(e,ep,tp) return tp==ep end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
 e:SetLabel(ev) e:SetLabelObject(re)
 Duel.SetChainLimit(s.chainlimit)
end
function s.op(e,tp,eg,ep,ev,re,r,rp)
 local x=Effect.CreateEffect(e:GetHandler())
 x:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) x:SetCode(EFFECT_TOSS_DICE_CHOOSE)
 x:SetLabel(e:GetLabel()) x:SetLabelObject(e:GetLabelObject())
 x:SetCondition(function(x,tp,eg,ep,ev,re) return re==x:GetLabelObject() and Duel.GetCurrentChain()==x:GetLabel() end)
 x:SetOperation(function(x,tp,eg,ep,ev)
  local n=(ev&0xff)+(ev>>16)
  local res={Duel.GetDiceResult()}
  for i=1,n do res[i]=1 end
  Duel.SetDiceResult(table.unpack(res))
 end)
 x:SetCountLimit(1) x:SetReset(RESET_CHAIN) Duel.RegisterEffect(x,tp)
end
function s.rolltg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
 Duel.SetOperationInfo(0,CATEGORY_DICE,nil,0,tp,1)
 local g=Duel.GetFieldGroup(tp,0,LOCATION_ONFIELD)
 if #g>0 then
  Duel.SetPossibleOperationInfo(0,CATEGORY_REMOVE,g,1,1-tp,LOCATION_ONFIELD)
  Duel.SetPossibleOperationInfo(0,CATEGORY_DESTROY,g,1,1-tp,LOCATION_ONFIELD)
 end
 Duel.SetPossibleOperationInfo(0,CATEGORY_DESTROY,e:GetHandler(),1,tp,LOCATION_MZONE)
 Duel.SetChainLimit(s.chainlimit)
end
function s.rollop(e,tp,eg,ep,ev,re,r,rp)
 local d=Duel.TossDice(tp,1)
 if d==6 then
  if e:GetHandler():IsRelateToEffect(e) then Duel.Destroy(e:GetHandler(),REASON_EFFECT) end
 else
  local g=Duel.GetMatchingGroup(d==1 and Card.IsAbleToRemove or Card.IsDestructable,tp,0,LOCATION_ONFIELD,nil)
  if #g==0 then return end
  Duel.Hint(HINT_SELECTMSG,tp,d==1 and HINTMSG_REMOVE or HINTMSG_DESTROY)
  local tc=g:Select(tp,1,1,nil) Duel.HintSelection(tc)
  if d==1 then Duel.Remove(tc,POS_FACEUP,REASON_EFFECT) else Duel.Destroy(tc,REASON_EFFECT) end
 end
end
