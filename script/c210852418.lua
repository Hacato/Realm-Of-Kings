--Big Bang Dragon Blow
local s,id=GetID()
function s.initial_effect(c)
 c:EnableReviveLimit()
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_SINGLE)
 e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE|EFFECT_FLAG_UNCOPYABLE)
 e1:SetCode(EFFECT_SPSUMMON_CONDITION)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetCategory(CATEGORY_EQUIP)
 e2:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_F)
 e2:SetCode(EVENT_SPSUMMON_SUCCESS)
 e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
 e2:SetTarget(s.eqtg)
 e2:SetOperation(s.eqop)
 c:RegisterEffect(e2)
 local effect=Effect.CreateEffect(c)
 effect:SetType(EFFECT_TYPE_QUICK_O)
 effect:SetRange(LOCATION_MZONE)
 effect:SetCode(EVENT_FREE_CHAIN)
 effect:SetCountLimit(1)
 effect:SetCategory(CATEGORY_DESTROY|CATEGORY_DAMAGE)
 effect:SetCost(s.descost)
 effect:SetTarget(s.destg)
 effect:SetOperation(s.desop)
 local grant=Effect.CreateEffect(c)
 grant:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_GRANT)
 grant:SetRange(LOCATION_SZONE)
 grant:SetTargetRange(LOCATION_MZONE,LOCATION_MZONE)
 grant:SetTarget(function(e,tc) return e:GetHandler():GetEquipTarget()==tc end)
 grant:SetLabelObject(effect)
 c:RegisterEffect(grant)
end
s.material_race=RACE_MACHINE
s.listed_names={46232525}
function s.eqtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsFaceup() and chkc~=e:GetHandler() end
 if chk==0 then return true end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)
 Duel.SelectTarget(tp,Card.IsFaceup,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,e:GetHandler())
end
function s.eqop(e,tp,eg,ep,ev,re,r,rp)
 local c=e:GetHandler()
 local tc=Duel.GetFirstTarget()
 if not c:IsRelateToEffect(e) or not c:IsLocation(LOCATION_MZONE) or c:IsFacedown() then return end
 if not tc or not tc:IsRelateToEffect(e) or tc:IsFacedown() or Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then
  Duel.SendtoGrave(c,REASON_EFFECT)
  return
 end
 s.equipop(c,e,tp,tc)
end
function s.equipop(c,e,tp,tc)
 if Duel.Equip(tp,c,tc) then
  local e1=Effect.CreateEffect(c)
  e1:SetType(EFFECT_TYPE_SINGLE)
  e1:SetCode(EFFECT_EQUIP_LIMIT)
  e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
  e1:SetValue(function(e,tc) return tc==e:GetLabelObject() end)
  e1:SetLabelObject(tc)
  e1:SetReset(RESET_EVENT|RESETS_STANDARD)
  c:RegisterEffect(e1)
  return true
 end
 return false
end
function s.descost(e,tp,eg,ep,ev,re,r,rp,chk)
 local c=e:GetHandler()
 if chk==0 then return Duel.CheckReleaseGroupCost(tp,nil,1,false,nil,c) end
 local g=Duel.SelectReleaseGroupCost(tp,nil,1,1,false,nil,c)
 Duel.Release(g,REASON_COST)
 e:SetLabel((g:GetFirst():GetPreviousRaceOnField()&RACE_DRAGON)~=0 and 1 or 0)
end
function s.atk(c) return math.max(0,c:GetTextAttack()) end
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetFieldGroupCount(tp,0,LOCATION_MZONE)>0 end
 local g=Duel.GetFieldGroup(tp,0,LOCATION_MZONE)
 Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,#g,0,0)
 local dam=e:GetLabel()==1 and g:GetSum(s.atk) or select(2,g:GetMaxGroup(s.atk))
 Duel.SetPossibleOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,dam)
end
function s.desop(e,tp,eg,ep,ev,re,r,rp)
 local g=Duel.GetFieldGroup(tp,0,LOCATION_MZONE)
 if #g==0 or Duel.Destroy(g,REASON_EFFECT)==0 then return end
 local og=Duel.GetOperatedGroup():Filter(function(c) return g:IsContains(c) and c:IsPreviousLocation(LOCATION_MZONE) end,nil)
 if #og==0 then return end
 local dam=e:GetLabel()==1 and og:GetSum(s.atk) or select(2,og:GetMaxGroup(s.atk))
 Duel.Damage(1-tp,dam,REASON_EFFECT)
end
