--Gigantamax Grimmsnarl - Yell
local s,id=GetID()
function s.initial_effect(c)
 c:EnableReviveLimit()
 c:AddMustFirstBeXyzSummoned()
 Xyz.AddProcedure(c,s.matfilter,8,3)
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_FIELD)
 e1:SetCode(EFFECT_CANNOT_SELECT_BATTLE_TARGET)
 e1:SetRange(LOCATION_MZONE)
 e1:SetTargetRange(0,LOCATION_MZONE)
 e1:SetValue(function(e,tc) return tc~=e:GetHandler() and tc:IsFaceup() and tc:IsAttribute(ATTRIBUTE_DARK) and tc:IsControler(e:GetHandlerPlayer()) end)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
 e2:SetCode(EFFECT_DESTROY_REPLACE)
 e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 e2:SetRange(LOCATION_MZONE)
 e2:SetTarget(s.reptg)
 c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetDescription(aux.Stringid(id,0))
 e3:SetCategory(CATEGORY_NEGATE)
 e3:SetType(EFFECT_TYPE_QUICK_O)
 e3:SetCode(EVENT_CHAINING)
 e3:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
 e3:SetRange(LOCATION_MZONE)
 e3:SetCondition(s.negcon)
 e3:SetCost(s.negcost)
 e3:SetTarget(s.negtg)
 e3:SetOperation(s.negop)
 c:RegisterEffect(e3)
 local e4=Effect.CreateEffect(c)
 e4:SetDescription(aux.Stringid(id,1))
 e4:SetCategory(CATEGORY_ATKCHANGE+CATEGORY_DEFCHANGE)
 e4:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
 e4:SetCode(EVENT_PRE_DAMAGE_CALCULATE)
 e4:SetRange(LOCATION_MZONE)
 e4:SetCondition(function(e) return e:GetHandler():GetBattleTarget()~=nil end)
 e4:SetOperation(s.atkop)
 c:RegisterEffect(e4)
end
function s.matfilter(c)
 return c:IsAttribute(ATTRIBUTE_DARK) and c:IsRace(RACE_FAIRY)
end
function s.reptg(e,tp,eg,ep,ev,re,r,rp,chk)
 local c=e:GetHandler()
 if chk==0 then return not c:IsReason(REASON_REPLACE|REASON_RULE) and c:CheckRemoveOverlayCard(tp,1,REASON_EFFECT) end
 if not Duel.SelectEffectYesNo(tp,c,96) then return false end
 return c:RemoveOverlayCard(tp,1,1,REASON_EFFECT)>0
end
function s.negcon(e,tp,eg,ep,ev,re,r,rp)
 return rp==1-tp and Duel.IsChainNegatable(ev) and not e:GetHandler():IsStatus(STATUS_BATTLE_DESTROYED)
end
function s.negcost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return e:GetHandler():CheckRemoveOverlayCard(tp,2,REASON_COST) end
 e:GetHandler():RemoveOverlayCard(tp,2,2,REASON_COST)
end
function s.negtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
 Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
end
function s.negop(e,tp,eg,ep,ev,re,r,rp)
 local c=e:GetHandler()
 local rc=re:GetHandler()
 if Duel.NegateActivation(ev) and c:IsRelateToEffect(e) and c:IsFaceup() and c:IsType(TYPE_XYZ)
  and rc~=c and rc:IsRelateToEffect(re) and not rc:IsImmuneToEffect(e) and not rc:IsType(TYPE_TOKEN)
  and (not rc:IsMonster() or rc:IsCanBeXyzMaterial(c,tp,REASON_EFFECT)) then
  rc:CancelToGrave()
  Duel.Overlay(c,rc,true)
 end
end
function s.atkop(e,tp,eg,ep,ev,re,r,rp)
 local c=e:GetHandler()
 if not c:IsRelateToEffect(e) or not c:IsFaceup() then return end
 local atk=c:GetOverlayCount()*300
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_SINGLE)
 e1:SetCode(EFFECT_UPDATE_ATTACK)
 e1:SetValue(atk)
 e1:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_DAMAGE_CAL)
 c:RegisterEffect(e1)
 local e2=e1:Clone()
 e2:SetCode(EFFECT_UPDATE_DEFENSE)
 c:RegisterEffect(e2)
end
