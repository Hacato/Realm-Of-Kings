--Dragon Force
local s,id=GetID()
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetCategory(CATEGORY_ATKCHANGE)
 e:SetType(EFFECT_TYPE_ACTIVATE)
 e:SetCode(EVENT_FREE_CHAIN)
 e:SetProperty(EFFECT_FLAG_DAMAGE_STEP)
 e:SetHintTiming(TIMING_DAMAGE_STEP)
 e:SetCondition(aux.StatChangeDamageStepCondition)
 e:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
 e:SetTarget(s.tg)
 e:SetOperation(s.op)
 c:RegisterEffect(e)
end
function s.filter(c,e)
 return c:IsFaceup() and c:IsSetCard(0x705) and (not e or not c:IsImmuneToEffect(e))
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.filter,tp,LOCATION_MZONE,0,1,nil) end
end
function s.op(e,tp,eg,ep,ev,re,r,rp)
 local g=Duel.GetMatchingGroup(s.filter,tp,LOCATION_MZONE,0,nil,e)
 if #g==0 then return end
 local c=e:GetHandler()
 local fid=c:GetFieldID()
 for tc in g:Iter() do
  local e1=Effect.CreateEffect(c)
  e1:SetType(EFFECT_TYPE_SINGLE)
  e1:SetCode(EFFECT_SET_ATTACK_FINAL)
  e1:SetValue(tc:GetAttack()*2)
  e1:SetReset(RESETS_STANDARD_PHASE_END)
  tc:RegisterEffect(e1)
  tc:RegisterFlagEffect(id,RESETS_STANDARD_PHASE_END,0,1,fid)
 end
 g:KeepAlive()
 local e2=Effect.CreateEffect(c)
 e2:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
 e2:SetCode(EVENT_PHASE|PHASE_END)
 e2:SetReset(RESET_PHASE|PHASE_END)
 e2:SetCountLimit(1)
 e2:SetLabel(fid)
 e2:SetLabelObject(g)
 e2:SetOperation(s.rmvop)
 Duel.RegisterEffect(e2,tp)
end
function s.rmvop(e,tp,eg,ep,ev,re,r,rp)
 local g=e:GetLabelObject()
 local rg=g:Filter(function(c,fid) return c:GetFlagEffectLabel(id)==fid end,nil,e:GetLabel())
 g:DeleteGroup()
 if #rg>0 then Duel.Remove(rg,POS_FACEUP,REASON_EFFECT) end
end
