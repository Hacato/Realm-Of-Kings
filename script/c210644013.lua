--Mask of Gilfer
Duel.LoadScript("fiend-mask-utility.lua")
local s,id=GetID()
local FLAG_TAX=id*10+1
local FLAG_REFUND=id*10+2
function s.initial_effect(c)
 aux.AddEquipProcedure(c)
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_EQUIP)
 e1:SetCode(EFFECT_UPDATE_ATTACK)
 e1:SetValue(function(e) local tc=e:GetHandler():GetEquipTarget() return tc and (tc:IsRace(RACE_FIEND) and 500 or -500) or 0 end)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,0))
 e2:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
 e2:SetCode(EVENT_PAY_LPCOST)
 e2:SetRange(LOCATION_SZONE)
 e2:SetCondition(s.reccon)
 e2:SetOperation(s.recop)
 c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetDescription(aux.Stringid(id,1))
 e3:SetType(EFFECT_TYPE_FIELD)
 e3:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
 e3:SetCode(EFFECT_ACTIVATE_COST)
 e3:SetRange(LOCATION_SZONE)
 e3:SetTargetRange(1,1)
 e3:SetCondition(s.taxcon)
 e3:SetTarget(s.actarget)
 e3:SetCost(s.costchk)
 e3:SetOperation(s.costop)
 c:RegisterEffect(e3)
 local e4=Effect.CreateEffect(c)
 e4:SetType(EFFECT_TYPE_FIELD)
 e4:SetCode(id)
 e4:SetRange(LOCATION_SZONE)
 e4:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
 e4:SetTargetRange(1,1)
 e4:SetCondition(s.taxcon)
 c:RegisterEffect(e4)
 local e5=Effect.CreateEffect(c)
 e5:SetDescription(aux.Stringid(id,2))
 e5:SetCategory(CATEGORY_TOHAND|CATEGORY_SEARCH)
 e5:SetProperty(EFFECT_FLAG_DELAY)
 e5:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
 e5:SetCode(EVENT_TO_GRAVE)
 e5:SetCountLimit(1,id)
 e5:SetCondition(s.thcon)
 e5:SetCost(s.thcost)
 e5:SetTarget(s.thtg)
 e5:SetOperation(s.thop)
 c:RegisterEffect(e5)
end
function s.reccon(e,tp,eg,ep,ev,re,r,rp)
 local c=e:GetHandler()
 local tc=c:GetEquipTarget()
 return tc and tc:IsRace(RACE_FIEND) and ep==tp and re and re:GetHandler()==tc
  and not Duel.IsChainSolving() and c:GetFlagEffect(FLAG_REFUND)==0 and ev>0
end
function s.recop(e,tp,eg,ep,ev,re,r,rp)
 e:GetHandler():RegisterFlagEffect(FLAG_REFUND,RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END,0,1)
 Duel.Recover(tp,ev,REASON_EFFECT)
end
function s.taxcon(e)
 local c=e:GetHandler()
 local tc=c:GetEquipTarget()
 return tc and not tc:IsRace(RACE_FIEND) and c:GetFlagEffect(FLAG_TAX)==0
end
function s.actarget(e,te,tp)
 local tc=e:GetHandler():GetEquipTarget()
 return tc and te:GetHandler()==tc and tc:IsControler(tp)
end
function s.costchk(e,te,tp)
 local tc=e:GetHandler():GetEquipTarget()
 if not tc then return false end
 local sum=0
 for _,me in ipairs({Duel.GetPlayerEffect(tp,id)}) do
  if me:GetHandler():GetEquipTarget()==tc then sum=sum+math.max(tc:GetBaseAttack(),0) end
 end
 return sum==0 or Duel.CheckLPCost(tp,sum)
end
function s.costop(e,tp)
 local c=e:GetHandler()
 local tc=c:GetEquipTarget()
 if not tc then return end
 c:RegisterFlagEffect(FLAG_TAX,RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END,0,1)
 local atk=math.max(tc:GetBaseAttack(),0)
 if atk>0 then Duel.PayLPCost(tp,atk) end
end
function s.thcon(e)
 local c=e:GetHandler()
 return c:IsPreviousPosition(POS_FACEUP) and c:IsPreviousLocation(LOCATION_ONFIELD)
end
function s.thfilter(c,v)
 return c:IsRace(RACE_FIEND) and c:IsAbleToHand() and (c:GetAttack()==v or c:GetDefense()==v)
end
function s.matfilter(c,tp)
 return FiendMask.NormalFiend(c) and c:IsAbleToGraveAsCost()
  and (Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,c,c:GetAttack())
   or Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,c,c:GetDefense()))
end
function s.thcost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.CheckLPCost(tp,500) and Duel.IsExistingMatchingCard(s.matfilter,tp,LOCATION_DECK,0,1,nil,tp) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
 local tc=Duel.SelectMatchingCard(tp,s.matfilter,tp,LOCATION_DECK,0,1,1,nil,tp):GetFirst()
 if not tc then return end
 local atk,def=tc:GetAttack(),tc:GetDefense()
 local b1=Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,tc,atk)
 local b2=Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,tc,def)
 Duel.PayLPCost(tp,500)
 Duel.SendtoGrave(tc,REASON_COST)
 local v=b1 and (not b2 or Duel.SelectOption(tp,aux.Stringid(id,4),aux.Stringid(id,5))==0) and atk or def
 e:SetLabel(v)
end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
 Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
function s.thop(e,tp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil,e:GetLabel())
 if #g>0 and Duel.SendtoHand(g,nil,REASON_EFFECT)>0 then Duel.ConfirmCards(1-tp,g) end
end
