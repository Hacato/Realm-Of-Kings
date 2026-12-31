-- KNSB Explooosion!!!
local s,id=GetID()
Duel.LoadScript('rok-knsb.lua')
local k=ROK_KNSB
function s.initial_effect(c)
 k.init(c)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_ACTIVATE)
 e:SetCode(EVENT_FREE_CHAIN)
 e:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
 e:SetCategory(CATEGORY_DESTROY+CATEGORY_DAMAGE)
 e:SetTarget(function(e,tp,eg,ep,ev,re,r,rp,chk)
  local n=Duel.GetFlagEffect(tp,k.ALL)
  if chk==0 then return n>0 and (Duel.GetTurnCount()>1 or Duel.GetFieldGroupCount(tp,0,LOCATION_ONFIELD)>0) end
  if n>=5 then Duel.SetChainLimit(function(e,rp,p) return rp==p end) end
  if Duel.GetTurnCount()>1 then Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,n*(n>=5 and 500 or 300)) end
 end)
 e:SetOperation(s.op)
 c:RegisterEffect(e)
end
function s.op(e,tp)
 local n=Duel.GetFlagEffect(tp,k.ALL)
 local g=Duel.GetFieldGroup(tp,0,LOCATION_ONFIELD)
 if #g>0 and n>0 then
  if n<5 then Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY) g=g:Select(tp,1,math.min(n,#g),nil) end
  Duel.Destroy(g,REASON_EFFECT)
 end
 if n>0 and Duel.GetTurnCount()>1 then Duel.Damage(1-tp,n*(n>=5 and 500 or 300),REASON_EFFECT) end
end
