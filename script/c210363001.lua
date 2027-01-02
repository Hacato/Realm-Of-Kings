--Metalmorphed Blast Sphere
local s,id=GetID()
Duel.LoadScript("dark-machine-coin.lua")
function s.initial_effect(c)
 local e1=Effect.CreateEffect(c)
 e1:SetDescription(aux.Stringid(id,0))
 e1:SetCategory(CATEGORY_EQUIP)
 e1:SetType(EFFECT_TYPE_QUICK_O)
 e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
 e1:SetCode(EVENT_FREE_CHAIN)
 e1:SetRange(LOCATION_HAND|LOCATION_MZONE)
 e1:SetHintTiming(0,TIMING_MAIN_END)
 e1:SetCountLimit(1,id)
 e1:SetCondition(s.eqcon)
 e1:SetTarget(s.eqtg)
 e1:SetOperation(s.eqop)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,1))
 e2:SetCategory(CATEGORY_COIN|CATEGORY_DAMAGE|CATEGORY_TOHAND)
 e2:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
 e2:SetProperty(EFFECT_FLAG_DELAY|EFFECT_FLAG_DAMAGE_STEP)
 e2:SetCode(EVENT_TO_GRAVE)
 e2:SetCountLimit(1,{id,1})
 e2:SetCondition(s.damcon)
 e2:SetTarget(s.damtg)
 e2:SetOperation(s.damop)
 c:RegisterEffect(e2)
end
s.toss_coin=true
s.listed_names={3113667}
s.listed_series={SET_METALMORPH}
function s.cfilter(c) return c:IsFaceup() and c:IsAttribute(ATTRIBUTE_DARK) and c:IsRace(RACE_MACHINE) and not c:IsCode(id) end
function s.eqcon(e,tp) return Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_MZONE,0,1,nil) end
function s.eqfilter(c,sc) return c~=sc and c:IsFaceup() end
function s.eqtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 local c=e:GetHandler()
 if chkc then return chkc:IsLocation(LOCATION_MZONE) and s.eqfilter(chkc,c) end
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0 and Duel.IsExistingTarget(s.eqfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,c,c) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)
 local g=Duel.SelectTarget(tp,s.eqfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,c,c)
 Duel.SetOperationInfo(0,CATEGORY_EQUIP,c,1,tp,0)
end
function s.eqop(e,tp)
 local c=e:GetHandler()
 local tc=Duel.GetFirstTarget()
 if not c:IsRelateToEffect(e) or (c:IsLocation(LOCATION_MZONE) and c:IsFacedown()) or not tc or not tc:IsRelateToEffect(e) or not tc:IsFaceup() or Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then return end
 if not Duel.Equip(tp,c,tc,true) then return end
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_SINGLE)
 e1:SetCode(EFFECT_EQUIP_LIMIT)
 e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
 e1:SetReset(RESET_EVENT|RESETS_STANDARD)
 e1:SetValue(function(e,c) return c==e:GetLabelObject() end)
 e1:SetLabelObject(tc)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetType(EFFECT_TYPE_EQUIP)
 e2:SetCode(EFFECT_UPDATE_ATTACK)
 e2:SetValue(-2900)
 e2:SetReset(RESET_EVENT|RESETS_STANDARD)
 c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetType(EFFECT_TYPE_EQUIP)
 e3:SetCode(EFFECT_DISABLE)
 e3:SetCondition(s.negcon)
 e3:SetReset(RESET_EVENT|RESETS_STANDARD)
 c:RegisterEffect(e3)
 local e4=e3:Clone()
 e4:SetCode(EFFECT_DISABLE_EFFECT)
 e4:SetValue(RESET_TURN_SET)
 c:RegisterEffect(e4)
end
function s.negcon(e)
 local tc=e:GetHandler():GetEquipTarget()
 return tc and tc:IsFaceup() and tc:GetAttack()==0
end
function s.damcon(e)
 local c=e:GetHandler()
 local ec=c:GetPreviousEquipTarget()
 return c:IsPreviousLocation(LOCATION_SZONE) and c:IsReason(REASON_LOST_TARGET) and ec and ec:IsReason(REASON_DESTROY)
end
function s.damtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
 local ec=e:GetHandler():GetPreviousEquipTarget()
 local val=math.max(0,ec and ec:GetBaseAttack() or 0)//2
 e:SetLabel(val)
 Duel.SetOperationInfo(0,CATEGORY_COIN,nil,0,tp,2)
 Duel.SetPossibleOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,val)
 Duel.SetPossibleOperationInfo(0,CATEGORY_TOHAND,e:GetHandler(),1,tp,LOCATION_GRAVE)
end
function s.damop(e,tp)
 local ct=DarkMachine.Heads(DarkMachine.Coin(e,tp,2,true,false))
 if ct>0 and e:GetLabel()>0 then Duel.Damage(1-tp,e:GetLabel(),REASON_EFFECT) end
 local c=e:GetHandler()
 if ct==2 and c:IsRelateToEffect(e) and c:IsLocation(LOCATION_GRAVE) and c:IsAbleToHand() and aux.NecroValleyFilter(aux.TRUE)(c) and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then
  Duel.BreakEffect()
  Duel.SendtoHand(c,nil,REASON_EFFECT)
 end
end
