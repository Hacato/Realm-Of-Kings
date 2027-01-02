--Red-Eyes Metalmorph
local s,id=GetID()
local SET=0x3b
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_ACTIVATE)
 e:SetCode(EVENT_FREE_CHAIN)
 e:SetCategory(CATEGORY_EQUIP)
 e:SetProperty(EFFECT_FLAG_CARD_TARGET)
 e:SetCost(aux.RemainFieldCost)
 e:SetTarget(s.tg)
 e:SetOperation(s.op)
 c:RegisterEffect(e)
 local e2=Effect.CreateEffect(c)
 e2:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_O)
 e2:SetRange(LOCATION_SZONE)
 e2:SetCode(EVENT_BATTLE_DESTROYING)
 e2:SetCategory(CATEGORY_EQUIP)
 e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
 e2:SetCondition(s.cc)
 e2:SetTarget(s.ct)
 e2:SetOperation(s.co)
 c:RegisterEffect(e2)
end
s.listed_series={SET}
function s.eq(c) return c:IsFaceup() and c:IsSetCard(SET) end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_MZONE) and s.eq(chkc) end
 if chk==0 then return Duel.IsExistingTarget(s.eq,tp,LOCATION_MZONE,0,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)
 Duel.SelectTarget(tp,s.eq,tp,LOCATION_MZONE,0,1,1,nil)
 Duel.SetOperationInfo(0,CATEGORY_EQUIP,e:GetHandler(),1,0,0)
end
function s.limit(e,c) return c==e:GetLabelObject() end
function s.registerlimit(c,tc)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_SINGLE)
 e:SetCode(EFFECT_EQUIP_LIMIT)
 e:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
 e:SetReset(RESET_EVENT|RESETS_STANDARD)
 e:SetLabelObject(tc)
 e:SetValue(s.limit)
 c:RegisterEffect(e)
end
function s.op(e,tp)
 local c,tc=e:GetHandler(),Duel.GetFirstTarget()
 if not c:IsRelateToEffect(e) or c:IsStatus(STATUS_LEAVE_CONFIRMED) or not tc or not tc:IsRelateToEffect(e) or not tc:IsFaceup() or not Duel.Equip(tp,c,tc) then c:CancelToGrave(false);return end
 s.registerlimit(c,tc);c:CancelToGrave()
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_EQUIP)
 e1:SetCode(EFFECT_UPDATE_ATTACK)
 e1:SetValue(300)
 e1:SetReset(RESET_EVENT|RESETS_STANDARD)
 c:RegisterEffect(e1)
 local e2=e1:Clone();e2:SetCode(EFFECT_UPDATE_DEFENSE);c:RegisterEffect(e2)
 local e3=e1:Clone();e3:SetCode(EFFECT_INDESTRUCTABLE_EFFECT);e3:SetValue(1);c:RegisterEffect(e3)
end
function s.cc(e,tp,eg)
 local ec=e:GetHandler():GetEquipTarget()
 local bc=ec and ec:GetBattleTarget()
 return ec and eg:IsContains(ec) and ec:IsControler(tp) and bc and bc:IsReason(REASON_BATTLE) and bc:IsPreviousControler(1-tp)
end
function s.cf(c) return c:IsMonster() and not c:IsForbidden() end
function s.ct(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsControler(1-tp) and chkc:IsLocation(LOCATION_MZONE|LOCATION_GRAVE) and s.cf(chkc) end
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0 and Duel.IsExistingTarget(aux.NecroValleyFilter(s.cf),tp,0,LOCATION_MZONE|LOCATION_GRAVE,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)
 local g=Duel.SelectTarget(tp,aux.NecroValleyFilter(s.cf),tp,0,LOCATION_MZONE|LOCATION_GRAVE,1,1,nil)
 Duel.SetOperationInfo(0,CATEGORY_EQUIP,g,1,tp,0)
end
-- Capture cards remember which particular Metalmorph equipped them. One contribution
-- per source group yields floor(half combined original ATK), even for odd ATK values.
function s.atk(e)
 local c=e:GetHandler();local ec=c:GetEquipTarget();if not ec then return 0 end
 local source=c:GetFlagEffectLabel(id);if not source then return 0 end
 local sum,first=0,nil
 for tc in ec:GetEquipGroup():Iter() do
  if tc:GetFlagEffectLabel(id)==source then
   sum=sum+(tc:GetFlagEffectLabel(id+1) or 0)
   if not first or tc:GetFieldID()<first:GetFieldID() then first=tc end
  end
 end
 return first==c and sum//2 or 0
end
function s.co(e,tp)
 local c=e:GetHandler();local ec=c:GetEquipTarget();local tc=Duel.GetFirstTarget()
 if not c:IsRelateToEffect(e) or not ec or not ec:IsFaceup() or not tc or not tc:IsRelateToEffect(e) or not aux.NecroValleyFilter(s.cf)(tc) or Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then return end
 local atk=math.max(0,tc:GetBaseAttack())
 if not Duel.Equip(tp,tc,ec) then return end
 s.registerlimit(tc,ec)
 tc:RegisterFlagEffect(id,RESET_EVENT|RESETS_STANDARD,0,1,c:GetFieldID())
 tc:RegisterFlagEffect(id+1,RESET_EVENT|RESETS_STANDARD,0,1,atk)
 local e1=Effect.CreateEffect(tc)
 e1:SetType(EFFECT_TYPE_EQUIP)
 e1:SetCode(EFFECT_UPDATE_ATTACK)
 e1:SetValue(s.atk)
 e1:SetReset(RESET_EVENT|RESETS_STANDARD)
 tc:RegisterEffect(e1)
end
