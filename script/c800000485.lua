--Astral Accord — Civilian Protection Protocol
-- Original design: Astra Hacato; implementation: Maren Vale
local s,id=GetID()
local FC=0x1a4
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetDescription(aux.Stringid(id,0))
 e:SetCategory(CATEGORY_COUNTER)
 e:SetType(EFFECT_TYPE_ACTIVATE)
 e:SetCode(EVENT_ATTACK_ANNOUNCE)
 e:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
 e:SetCondition(s.atkcon)
 e:SetOperation(s.atkop)
 c:RegisterEffect(e)
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,1))
 e2:SetType(EFFECT_TYPE_ACTIVATE)
 e2:SetCode(EVENT_CHAINING)
 e2:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
 e2:SetCondition(s.con)
 e2:SetOperation(s.op)
 c:RegisterEffect(e2)
end
s.listed_names={800000480}
s.listed_series={0x1a04}
function s.atkcon(e,tp) return Duel.GetAttacker() and Duel.GetAttacker():IsControler(1-tp) end
function s.obs(c) return c:IsFaceup() and c:IsCode(800000480) and c:IsCanAddCounter(FC,1) end
function s.atkop(e,tp)
 if not Duel.NegateAttack() then return end
 local obs=Duel.GetFirstMatchingCard(s.obs,tp,LOCATION_SZONE,0,nil)
 if obs and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then obs:AddCounter(FC,1) end
end
function s.ally(c,tp) return c:IsFaceup() and c:IsLocation(LOCATION_MZONE) and c:IsControler(tp) and c:IsSetCard(0x1a04) end
function s.con(e,tp,eg,ep,ev,re,r,rp)
 if ep~=1-tp then return false end
 local ex,g,n,p,loc=Duel.GetOperationInfo(ev,CATEGORY_DESTROY)
 if not ex then return false end
 if g then return n+g:FilterCount(s.ally,nil,tp)-#g>0 end
 -- Without a declared group, the destruction count must guarantee at least one
 -- relevant monster among all eligible controlled cards; avoid optional false positives.
 if p~=tp or not loc or (loc&LOCATION_MZONE)==0 then return false end
 local candidates=Duel.GetMatchingGroup(aux.TRUE,tp,loc&LOCATION_ONFIELD,0,nil)
 return n+candidates:FilterCount(s.ally,nil,tp)-#candidates>0
end
function s.op(e,tp)
 local g=Duel.GetMatchingGroup(s.ally,tp,LOCATION_MZONE,0,nil,tp)
 for tc in g:Iter() do
  local e1=Effect.CreateEffect(e:GetHandler())
  e1:SetType(EFFECT_TYPE_SINGLE)
  e1:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
  e1:SetValue(function(e,re,rp) return rp==1-tp end)
  e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
  tc:RegisterEffect(e1)
 end
end
