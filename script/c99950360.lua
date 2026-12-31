Duel.LoadScript("msmm-later.lua")
local s,id=GetID()
local M=MSMM_LATER
s.listed_series={0x995}
function s.initial_effect(c)
 M.discard(c,id)
 local e=Effect.CreateEffect(c)
 e:SetDescription(aux.Stringid(id,1))
 e:SetCategory(CATEGORY_DESTROY|CATEGORY_ATKCHANGE)
 e:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
 e:SetCode(EVENT_SPSUMMON_SUCCESS)
 e:SetProperty(EFFECT_FLAG_CARD_TARGET|EFFECT_FLAG_DELAY)
 e:SetTarget(s.target)
 e:SetOperation(s.operation)
 c:RegisterEffect(e)
 M.copy_spell(c,id)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsControler(1-tp) and chkc:IsLocation(LOCATION_MZONE) and chkc:IsFaceup() end
 if chk==0 then return Duel.IsExistingTarget(Card.IsFaceup,tp,0,LOCATION_MZONE,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
 Duel.SelectTarget(tp,Card.IsFaceup,tp,0,LOCATION_MZONE,1,1,nil)
end
function s.operation(e,tp)
 local tc=Duel.GetFirstTarget()
 if not tc or not tc:IsRelateToEffect(e) or not tc:IsFaceup() then return end
 local p,seq,atk=tc:GetControler(),tc:GetSequence(),math.max(0,math.floor(tc:GetBaseAttack()/2))
 local g=Duel.GetMatchingGroup(function(c) return c:IsFaceup() and c:GetControler()==p and c:GetSequence()<5 and seq<5 and math.abs(c:GetSequence()-seq)==1 end,tp,LOCATION_MZONE,LOCATION_MZONE,nil)
 if Duel.Destroy(tc,REASON_EFFECT)==0 then return end
 for sc in aux.Next(g) do
  if sc:IsFaceup() and sc:IsLocation(LOCATION_MZONE) then
   local e1=Effect.CreateEffect(e:GetHandler())
   e1:SetType(EFFECT_TYPE_SINGLE)
   e1:SetCode(EFFECT_UPDATE_ATTACK)
   e1:SetValue(-atk)
   e1:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END|RESET_OPPO_TURN)
   sc:RegisterEffect(e1)
  end
 end
end
