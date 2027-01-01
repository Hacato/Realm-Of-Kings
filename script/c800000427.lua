--Static Shock
local s,id=GetID()
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetDescription(aux.Stringid(id,0))
 e:SetCategory(CATEGORY_DESTROY)
 e:SetType(EFFECT_TYPE_ACTIVATE)
 e:SetCode(EVENT_ATTACK_ANNOUNCE)
 e:SetCondition(s.con)
 e:SetTarget(s.tg)
 e:SetOperation(s.op)
 c:RegisterEffect(e)
end
s.listed_series={0x9008}
function s.con(e,tp)
 local a,t=Duel.GetAttacker(),Duel.GetAttackTarget()
 return a and a:IsControler(1-tp) and t and t:IsControler(tp) and t:IsFaceup() and t:IsSetCard(0x9008)
end
function s.filter(c)
 return not (c:IsFaceup() and c:IsSetCard(0x9008))
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 local g=Duel.GetMatchingGroup(s.filter,tp,LOCATION_MZONE,LOCATION_MZONE,nil)
 if chk==0 then return #g>0 end
 Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,#g,0,0)
end
function s.op(e,tp)
 local g=Duel.GetMatchingGroup(s.filter,tp,LOCATION_MZONE,LOCATION_MZONE,nil)
 if #g>0 then Duel.Destroy(g,REASON_EFFECT) end
end
