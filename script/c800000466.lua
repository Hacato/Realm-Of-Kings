--Fancy Safeguard
local s,id=GetID()
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetDescription(aux.Stringid(id,0))
 e:SetCategory(CATEGORY_DRAW)
 e:SetType(EFFECT_TYPE_ACTIVATE)
 e:SetCode(EVENT_ATTACK_ANNOUNCE)
 e:SetCondition(s.con)
 e:SetTarget(function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.IsPlayerCanDraw(tp,1) end;Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1) end)
 e:SetOperation(function(e,tp) if Duel.NegateAttack() then Duel.Draw(tp,1,REASON_EFFECT) end end)
 c:RegisterEffect(e)
end
s.listed_series={0x9008}
function s.con(e,tp)
 local a,t=Duel.GetAttacker(),Duel.GetAttackTarget()
 return a and a:IsControler(1-tp) and t and t:IsControler(tp) and t:IsFaceup() and t:IsSetCard(0x9008)
end
