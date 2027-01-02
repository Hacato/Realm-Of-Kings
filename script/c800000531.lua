--Explosive Demolition Wyrm Dangerous Bakhamut
--Rush-to-TCG implementation: Maren Vale
local s,id=GetID()
function s.initial_effect(c)
 c:EnableReviveLimit()
 Fusion.AddProcMix(c,true,true,800000533,800000535)
 local e1=Effect.CreateEffect(c)
 e1:SetDescription(aux.Stringid(id,0))
 e1:SetCategory(CATEGORY_DESTROY|CATEGORY_DAMAGE)
 e1:SetType(EFFECT_TYPE_IGNITION)
 e1:SetRange(LOCATION_MZONE)
 e1:SetCountLimit(1,id)
 e1:SetTarget(s.tg)
 e1:SetOperation(s.op)
 c:RegisterEffect(e1)
end
s.listed_names={800000533,800000535}
s.listed_series={0x801}
function s.filter(c) return c:IsFaceup() and c:IsSetCard(0x801) end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.filter,tp,LOCATION_ONFIELD,0,1,nil) and Duel.GetFieldGroupCount(tp,0,LOCATION_MZONE)>0 end
 -- Two cards minimum, controlled by different players; selections occur at resolution.
 Duel.SetOperationInfo(0,CATEGORY_DESTROY,nil,2,PLAYER_ALL,LOCATION_ONFIELD)
 Duel.SetPossibleOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,500)
end
function s.op(e,tp)
 local own=Duel.GetMatchingGroup(s.filter,tp,LOCATION_ONFIELD,0,nil)
 local opp=Duel.GetFieldGroup(tp,0,LOCATION_MZONE)
 if #own==0 or #opp==0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
 local g1=own:Select(tp,1,1,nil)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
 local g2=opp:Select(tp,1,math.min(2,#opp),nil)
 g1:Merge(g2)
 if Duel.Destroy(g1,REASON_EFFECT)>0 then
  local ct=Duel.GetOperatedGroup():FilterCount(function(c) return c:IsPreviousControler(1-tp) and c:IsPreviousLocation(LOCATION_MZONE) end,nil)
  if ct>0 then Duel.Damage(1-tp,ct*500,REASON_EFFECT) end
 end
end
