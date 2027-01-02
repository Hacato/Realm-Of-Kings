Duel.LoadScript("msmm-later.lua")
local s,id=GetID()
local M=MSMM_LATER
s.listed_series={0x995}
function s.initial_effect(c)
 M.discard(c,id)
 local e=Effect.CreateEffect(c)
 e:SetDescription(aux.Stringid(id,1))
 e:SetCategory(CATEGORY_DESTROY)
 e:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_F)
 e:SetCode(EVENT_SPSUMMON_SUCCESS)
 e:SetTarget(s.target)
 e:SetOperation(s.operation)
 c:RegisterEffect(e)
 M.copy_spell(c,id)
end
function s.filter(c)
 if not c:IsFaceup() or not c:IsDestructable() then return false end
 for _,eff in ipairs({c:GetOwnEffects()}) do
  if eff:IsHasCategory(CATEGORY_NEGATE|CATEGORY_DISABLE) or eff:GetCode()==EFFECT_DISABLE or eff:GetCode()==EFFECT_DISABLE_EFFECT or eff:GetCode()==EFFECT_DISABLE_TRAPMONSTER then return true end
 end
 return false
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
 Duel.SetOperationInfo(0,CATEGORY_DESTROY,nil,1,1-tp,LOCATION_ONFIELD)
end
function s.operation(e,tp)
 local g=Duel.GetMatchingGroup(s.filter,tp,0,LOCATION_ONFIELD,nil)
 if #g==0 then return end
 local n=Duel.GetMatchingGroupCount(M.sgirl,tp,LOCATION_SZONE,0,nil)+1
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
 Duel.Destroy(g:Select(tp,1,math.min(n,#g),nil),REASON_EFFECT)
end
