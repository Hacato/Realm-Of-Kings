--Red-Eyes Shield & Sword
local s,id=GetID()
local SET=0x3b
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_ACTIVATE)
 e:SetCode(EVENT_FREE_CHAIN)
 e:SetProperty(EFFECT_FLAG_DAMAGE_STEP)
 e:SetHintTiming(TIMING_DAMAGE_STEP)
 e:SetCondition(aux.StatChangeDamageStepCondition)
 e:SetTarget(s.tg)
 e:SetOperation(s.op)
 c:RegisterEffect(e)
end
s.listed_series={SET}
function s.sw(c) return c:IsFaceup() and not c:IsSetCard(SET) and not c:IsType(TYPE_LINK) end
function s.eq(c) return c:IsFaceup() and c:IsSetCard(SET) and not c:IsType(TYPE_LINK) end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return e:GetLabel()~=0 and chkc:IsControler(tp) and chkc:IsLocation(LOCATION_MZONE) and s.eq(chkc) end
 local b1=Duel.IsExistingMatchingCard(s.sw,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil)
 local b2=Duel.IsExistingTarget(s.eq,tp,LOCATION_MZONE,0,1,nil)
 if chk==0 then return b1 or b2 end
 local opt=b1 and (b2 and Duel.SelectOption(tp,aux.Stringid(id,0),aux.Stringid(id,1),aux.Stringid(id,2)) or 0) or 1
 e:SetLabel(opt)
 if opt==0 then
  e:SetProperty(EFFECT_FLAG_DAMAGE_STEP)
  e:SetCategory(CATEGORY_ATKCHANGE|CATEGORY_DEFCHANGE)
 else
  e:SetProperty(EFFECT_FLAG_DAMAGE_STEP|EFFECT_FLAG_CARD_TARGET)
  e:SetCategory(CATEGORY_EQUIP|CATEGORY_ATKCHANGE|CATEGORY_DEFCHANGE)
  aux.RemainFieldCost(e,tp,eg,ep,ev,re,r,rp,1)
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)
  Duel.SelectTarget(tp,s.eq,tp,LOCATION_MZONE,0,1,1,nil)
  Duel.SetOperationInfo(0,CATEGORY_EQUIP,e:GetHandler(),1,0,0)
 end
end
function s.op(e,tp)
 local c=e:GetHandler()
 local opt=e:GetLabel()
 -- Both modes resolve together in one chain operation; no BreakEffect between them.
 if opt==0 or opt==2 then
  local values={}
  for tc in Duel.GetMatchingGroup(s.sw,tp,LOCATION_MZONE,LOCATION_MZONE,nil):Iter() do values[#values+1]={tc,tc:GetAttack(),tc:GetDefense()} end
  for _,row in ipairs(values) do
   local tc,atk,def=table.unpack(row)
   local e1=Effect.CreateEffect(c)
   e1:SetType(EFFECT_TYPE_SINGLE)
   e1:SetCode(EFFECT_SET_ATTACK_FINAL)
   e1:SetReset(RESET_EVENT|RESETS_STANDARD)
   e1:SetValue(def)
   tc:RegisterEffect(e1)
   local e2=e1:Clone();e2:SetCode(EFFECT_SET_DEFENSE_FINAL);e2:SetValue(atk);tc:RegisterEffect(e2)
  end
 end
 if opt==1 or opt==2 then
  local tc=Duel.GetFirstTarget()
  if not c:IsRelateToEffect(e) or c:IsStatus(STATUS_LEAVE_CONFIRMED) or not tc or not tc:IsRelateToEffect(e) or not tc:IsFaceup() or not tc:IsControler(tp) or not Duel.Equip(tp,c,tc) then c:CancelToGrave(false);return end
  local e1=Effect.CreateEffect(c)
  e1:SetType(EFFECT_TYPE_EQUIP)
  e1:SetCode(EFFECT_SET_ATTACK_FINAL)
  e1:SetValue(function(e) local t=e:GetHandler():GetEquipTarget();return t and math.max(0,t:GetBaseAttack())+math.max(0,t:GetBaseDefense()) or 0 end)
  e1:SetReset(RESET_EVENT|RESETS_STANDARD)
  c:RegisterEffect(e1)
  local e2=e1:Clone();e2:SetCode(EFFECT_SET_DEFENSE_FINAL);c:RegisterEffect(e2)
  local e3=Effect.CreateEffect(c)
  e3:SetType(EFFECT_TYPE_SINGLE)
  e3:SetCode(EFFECT_EQUIP_LIMIT)
  e3:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
  e3:SetReset(RESET_EVENT|RESETS_STANDARD)
  e3:SetLabelObject(tc)
  e3:SetValue(function(e,c) return c==e:GetLabelObject() end)
  c:RegisterEffect(e3)
  c:CancelToGrave()
 end
end
