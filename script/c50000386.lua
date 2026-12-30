--Suu the Slime Lady
local s,id=GetID()
function s.initial_effect(c)
 c:EnableReviveLimit()
 Link.AddProcedure(c,nil,2,99,s.lcheck)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_SINGLE)
 e:SetCode(EFFECT_UPDATE_ATTACK)
 e:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 e:SetRange(LOCATION_MZONE)
 e:SetValue(function(e) return #e:GetHandler():GetLinkedGroup()*600 end)
 c:RegisterEffect(e)
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_SINGLE)
 e1:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET)
 e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 e1:SetRange(LOCATION_MZONE)
 e1:SetCondition(s.protcon)
 e1:SetValue(aux.tgoval)
 c:RegisterEffect(e1)
 local e2=e1:Clone()
 e2:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
 e2:SetValue(aux.indoval)
 c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_CONTINUOUS)
 e3:SetCode(EFFECT_DESTROY_REPLACE)
 e3:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 e3:SetRange(LOCATION_MZONE)
 e3:SetTarget(s.desreptg)
 e3:SetOperation(s.desrepop)
 c:RegisterEffect(e3)
end
s.listed_names={50000384}
function s.lcheck(g,lc)
 return g:IsExists(function(c) return c:IsCode(50000384) end,1,nil)
end
function s.protcon(e)
 return #e:GetHandler():GetLinkedGroup()>0
end
function s.repfilter(c,e,tp)
 return c:IsControler(tp) and c:IsLocation(LOCATION_MZONE) and c:IsDestructable(e) and not c:IsStatus(STATUS_DESTROY_CONFIRMED|STATUS_BATTLE_DESTROYED)
end
function s.desreptg(e,tp,eg,ep,ev,re,r,rp,chk)
 local c=e:GetHandler()
 local g=c:GetLinkedGroup()
 if chk==0 then return c:IsReason(REASON_BATTLE) and not c:IsReason(REASON_REPLACE) and g:IsExists(s.repfilter,1,nil,e,tp) end
 if Duel.SelectEffectYesNo(tp,c,96) then
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESREPLACE)
  local tc=g:FilterSelect(tp,s.repfilter,1,1,nil,e,tp):GetFirst()
  e:SetLabelObject(tc)
  tc:SetStatus(STATUS_DESTROY_CONFIRMED,true)
  return true
 end
 return false
end
function s.desrepop(e,tp,eg,ep,ev,re,r,rp)
 local tc=e:GetLabelObject()
 tc:SetStatus(STATUS_DESTROY_CONFIRMED,false)
 Duel.Destroy(tc,REASON_EFFECT|REASON_REPLACE)
end
