-- Splat Gear - Bomb
local s,id=GetID()
function s.initial_effect(c)
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_ACTIVATE)
 e1:SetCode(EVENT_FREE_CHAIN)
 e1:SetCategory(CATEGORY_EQUIP)
 e1:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_CONTINUOUS_TARGET)
 e1:SetTarget(s.eqtg)
 e1:SetOperation(s.eqop)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetType(EFFECT_TYPE_SINGLE)
 e2:SetCode(EFFECT_EQUIP_LIMIT)
 e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
 e2:SetValue(function(e,c) return s.filter(c,e:GetHandler()) end)
 c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetType(EFFECT_TYPE_EQUIP)
 e3:SetCode(EFFECT_DESTROY_SUBSTITUTE)
 e3:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
 e3:SetValue(function(e,re,r,rp) return (r&(REASON_BATTLE|REASON_EFFECT))~=0 and rp==1-e:GetHandlerPlayer() end)
 c:RegisterEffect(e3)
 local e4=Effect.CreateEffect(c)
 e4:SetType(EFFECT_TYPE_EQUIP)
 e4:SetCode(EFFECT_DIRECT_ATTACK)
 e4:SetCondition(function(e) local ec=e:GetHandler():GetEquipTarget() return ec and ec:IsControler(e:GetHandlerPlayer()) end)
 c:RegisterEffect(e4)
 local e5=Effect.CreateEffect(c)
 e5:SetDescription(aux.Stringid(id,0))
 e5:SetCategory(CATEGORY_DESTROY)
 e5:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
 e5:SetCode(EVENT_BATTLE_DAMAGE)
 e5:SetRange(LOCATION_SZONE)
 e5:SetCondition(s.descon)
 e5:SetTarget(s.destg)
 e5:SetOperation(s.desop)
 c:RegisterEffect(e5)
end
function s.gear(c)
 return c:IsSetCard(0x709) and c:IsType(TYPE_EQUIP) and c:IsType(TYPE_SPELL)
end
function s.filter(c,ec)
 return c:IsFaceup() and c:IsMonster() and not c:GetEquipGroup():IsExists(s.gear,1,ec)
end
function s.eqtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 local c=e:GetHandler()
 if chkc then return chkc:IsLocation(LOCATION_MZONE) and s.filter(chkc,c) end
 if chk==0 then return Duel.IsExistingTarget(s.filter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil,c) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)
 Duel.SelectTarget(tp,s.filter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil,c)
 Duel.SetOperationInfo(0,CATEGORY_EQUIP,c,1,0,0)
end
function s.eqop(e,tp,eg,ep,ev,re,r,rp)
 local c=e:GetHandler()
 local tc=Duel.GetFirstTarget()
 if c:IsRelateToEffect(e) and tc:IsRelateToEffect(e) and s.filter(tc,c) then Duel.Equip(tp,c,tc) end
end
function s.descon(e,tp,eg,ep,ev,re,r,rp)
 local ec=e:GetHandler():GetEquipTarget()
 return ep==1-tp and ec and eg:IsContains(ec)
end
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk)
 local g=Duel.GetFieldGroup(tp,0,LOCATION_MZONE)
 if chk==0 then return #g>0 end
 Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,#g,0,0)
end
function s.desop(e,tp,eg,ep,ev,re,r,rp)
 if e:GetHandler():IsRelateToEffect(e) then Duel.Destroy(Duel.GetFieldGroup(tp,0,LOCATION_MZONE),REASON_EFFECT) end
end
