--Red-Eyes Claw Shield
local s,id=GetID()
local SET=0x3b
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_ACTIVATE)
 e:SetCode(EVENT_FREE_CHAIN)
 e:SetCategory(CATEGORY_EQUIP|CATEGORY_CONTROL)
 e:SetProperty(EFFECT_FLAG_CARD_TARGET)
 e:SetCondition(function() return Duel.IsBattlePhase() end)
 e:SetCost(aux.RemainFieldCost)
 e:SetTarget(s.tg)
 e:SetOperation(s.op)
 c:RegisterEffect(e)
 local e2=Effect.CreateEffect(c)
 e2:SetType(EFFECT_TYPE_QUICK_O)
 e2:SetCode(EVENT_BE_BATTLE_TARGET)
 e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
 e2:SetRange(LOCATION_SZONE)
 e2:SetCondition(s.ac)
 e2:SetCost(s.once)
 e2:SetTarget(s.at)
 e2:SetOperation(s.ao)
 c:RegisterEffect(e2)
 local e3=e2:Clone()
 e3:SetCode(EVENT_CHAINING)
 e3:SetCondition(s.cc)
 e3:SetTarget(s.ct)
 e3:SetOperation(s.co)
 c:RegisterEffect(e3)
end
s.listed_series={SET}
function s.eq(c) return c:IsFaceup() and c:IsSetCard(SET) end
function s.ctrl(c) return c:IsFaceup() and c:IsControlerCanBeChanged() end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return false end
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingTarget(s.eq,tp,LOCATION_MZONE,0,1,nil) and Duel.IsExistingTarget(s.ctrl,tp,0,LOCATION_MZONE,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)
 local g1=Duel.SelectTarget(tp,s.eq,tp,LOCATION_MZONE,0,1,1,nil)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONTROL)
 local g2=Duel.SelectTarget(tp,s.ctrl,tp,0,LOCATION_MZONE,1,1,nil)
 Duel.SetOperationInfo(0,CATEGORY_EQUIP,g1,1,0,0)
 Duel.SetOperationInfo(0,CATEGORY_CONTROL,g2,1,tp,LOCATION_MZONE)
end
function s.op(e,tp)
 local c=e:GetHandler()
 local _,g1=Duel.GetOperationInfo(0,CATEGORY_EQUIP)
 local _,g2=Duel.GetOperationInfo(0,CATEGORY_CONTROL)
 local tc=g1 and g1:GetFirst()
 local oc=g2 and g2:GetFirst()
 if not c:IsRelateToEffect(e) or c:IsStatus(STATUS_LEAVE_CONFIRMED) or not tc or not tc:IsRelateToEffect(e) or not tc:IsFaceup() or not tc:IsControler(tp) or not Duel.Equip(tp,c,tc) then c:CancelToGrave(false);return end
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_SINGLE)
 e1:SetCode(EFFECT_EQUIP_LIMIT)
 e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
 e1:SetReset(RESET_EVENT|RESETS_STANDARD)
 e1:SetLabelObject(tc)
 e1:SetValue(function(e,c) return c==e:GetLabelObject() end)
 c:RegisterEffect(e1)
 c:CancelToGrave()
 if oc and oc:IsRelateToEffect(e) and oc:IsFaceup() and oc:IsControler(1-tp) then Duel.GetControl(oc,tp,PHASE_END,Duel.IsTurnPlayer(tp) and 1 or 2) end
end
function s.once(e,tp,eg,ep,ev,re,r,rp,chk)
 local c=e:GetHandler()
 if chk==0 then return not c:HasFlagEffect(id) end
 c:RegisterFlagEffect(id,RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END,0,1)
end
function s.ac(e,tp)
 local a,oc=Duel.GetAttacker(),Duel.GetAttackTarget()
 return e:GetHandler():GetEquipTarget() and a and a:IsControler(1-tp) and oc and oc:IsControler(tp)
end
function s.afilter(c,e,tp,a,oc)
 return c~=oc and c:IsControler(tp) and c:IsLocation(LOCATION_MZONE) and c:IsCanBeEffectTarget(e) and a:GetAttackableTarget():IsContains(c)
end
function s.at(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 local a,oc=Duel.GetAttacker(),Duel.GetAttackTarget()
 if not a or not oc then return false end
 if chkc then return s.afilter(chkc,e,tp,a,oc) end
 if chk==0 then return Duel.IsExistingTarget(s.afilter,tp,LOCATION_MZONE,0,1,nil,e,tp,a,oc) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
 Duel.SelectTarget(tp,s.afilter,tp,LOCATION_MZONE,0,1,1,nil,e,tp,a,oc)
end
function s.ao(e,tp)
 local tc=Duel.GetFirstTarget()
 local a=Duel.GetAttacker()
 if e:GetHandler():IsRelateToEffect(e) and e:GetHandler():GetEquipTarget() and tc and tc:IsRelateToEffect(e) and a and a:IsControler(1-tp) and not a:IsImmuneToEffect(e) and tc:IsControler(tp) and a:GetAttackableTarget():IsContains(tc) then Duel.ChangeAttackTarget(tc) end
end
function s.cc(e,tp,eg,ep,ev,re,r,rp)
 if not e:GetHandler():GetEquipTarget() or rp==tp or not re:IsHasProperty(EFFECT_FLAG_CARD_TARGET) then return false end
 local g=Duel.GetChainInfo(ev,CHAININFO_TARGET_CARDS)
 if not g or #g~=1 then return false end
 local tc=g:GetFirst()
 return tc:IsControler(tp) and tc:IsLocation(LOCATION_MZONE)
end
function s.cf(c,ev,oc) return c~=oc and Duel.CheckChainTarget(ev,c) end
function s.ct(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 local g=Duel.GetChainInfo(ev,CHAININFO_TARGET_CARDS)
 local oc=g and g:GetFirst()
 if not oc then return false end
 if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_MZONE) and s.cf(chkc,ev,oc) end
 if chk==0 then return Duel.IsExistingTarget(s.cf,tp,LOCATION_MZONE,0,1,nil,ev,oc) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
 Duel.SelectTarget(tp,s.cf,tp,LOCATION_MZONE,0,1,1,nil,ev,oc)
end
function s.co(e,tp,eg,ep,ev,re,r,rp)
 local tc=Duel.GetFirstTarget()
 if e:GetHandler():IsRelateToEffect(e) and e:GetHandler():GetEquipTarget() and tc and tc:IsRelateToEffect(e) and tc:IsControler(tp) and tc:IsLocation(LOCATION_MZONE) and Duel.CheckChainTarget(ev,tc) then Duel.ChangeTargetCard(ev,Group.FromCards(tc)) end
end
