--Slot Machine 7
local s,id=GetID()
Duel.LoadScript("dark-machine-coin.lua")
local SEVENS={67048711,86198326,81171949,210363007}
function s.initial_effect(c)
 c:SetUniqueOnField(1,0,id)
 local e1=Effect.CreateEffect(c)
 e1:SetDescription(aux.Stringid(id,0))
 e1:SetCategory(CATEGORY_DESTROY|CATEGORY_SPECIAL_SUMMON)
 e1:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_O)
 e1:SetRange(LOCATION_HAND|LOCATION_GRAVE)
 e1:SetCode(EVENT_TOSS_COIN)
 e1:SetProperty(EFFECT_FLAG_DELAY)
 e1:SetCondition(s.spcon)
 e1:SetTarget(s.sptg)
 e1:SetOperation(s.spop)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,1))
 e2:SetCategory(CATEGORY_COIN|CATEGORY_TOHAND|CATEGORY_SEARCH|CATEGORY_ATKCHANGE|CATEGORY_DEFCHANGE)
 e2:SetType(EFFECT_TYPE_IGNITION)
 e2:SetRange(LOCATION_MZONE)
 e2:SetCountLimit(1)
 e2:SetTarget(s.thtg)
 e2:SetOperation(s.thop)
 c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetType(EFFECT_TYPE_FIELD)
 e3:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET)
 e3:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
 e3:SetRange(LOCATION_MZONE)
 e3:SetTargetRange(LOCATION_SZONE,0)
 e3:SetTarget(s.protected)
 e3:SetValue(aux.tgoval)
 c:RegisterEffect(e3)
 local e4=Effect.CreateEffect(c)
 e4:SetDescription(aux.Stringid(id,2))
 e4:SetCategory(CATEGORY_POSITION|CATEGORY_TOGRAVE)
 e4:SetType(EFFECT_TYPE_QUICK_O)
 e4:SetCode(EVENT_CHAINING)
 e4:SetRange(LOCATION_MZONE)
 e4:SetCountLimit(1)
 e4:SetCondition(s.cpcon)
 e4:SetTarget(s.cptg)
 e4:SetOperation(s.cpop)
 c:RegisterEffect(e4)
 local e5=Effect.CreateEffect(c)
 e5:SetType(EFFECT_TYPE_SINGLE)
 e5:SetCode(EFFECT_IMMUNE_EFFECT)
 e5:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 e5:SetRange(LOCATION_MZONE)
 e5:SetCondition(s.econ)
 e5:SetValue(s.efilter)
 c:RegisterEffect(e5)
end
s.toss_coin=true
s.listed_names=SEVENS
function s.spcon(e)
 local ph=Duel.GetCurrentPhase()
 return ph~=PHASE_DAMAGE and ph~=PHASE_DAMAGE_CAL
end
function s.desfilter(c,tp)
 return c:IsAttribute(ATTRIBUTE_DARK) and c:IsRace(RACE_MACHINE) and (c:IsLocation(LOCATION_HAND) or c:IsFaceup())
  and c:IsDestructable() and Duel.GetMZoneCount(tp,c)>0
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
 local c=e:GetHandler()
 if chk==0 then return c:IsCanBeSpecialSummoned(e,0,tp,false,false) and aux.nvfilter(c)
  and Duel.IsExistingMatchingCard(s.desfilter,tp,LOCATION_HAND|LOCATION_MZONE,0,1,c,tp) end
 Duel.SetOperationInfo(0,CATEGORY_DESTROY,nil,1,tp,LOCATION_HAND|LOCATION_MZONE)
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,tp,0)
end
function s.spop(e,tp)
 local c=e:GetHandler()
 if not c:IsRelateToEffect(e) or not aux.NecroValleyFilter(aux.TRUE)(c) then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
 local g=Duel.SelectMatchingCard(tp,s.desfilter,tp,LOCATION_HAND|LOCATION_MZONE,0,1,1,c,tp)
 if #g>0 and Duel.Destroy(g,REASON_EFFECT)>0 and c:IsRelateToEffect(e) and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then
  Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
 end
end
function s.seven(c) return c:IsSpell() and c:IsCode(table.unpack(SEVENS)) end
function s.thfilter(c) return s.seven(c) and c:IsAbleToHand() end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.thfilter),tp,LOCATION_DECK|LOCATION_GRAVE,0,1,nil) end
 Duel.SetOperationInfo(0,CATEGORY_COIN,nil,0,tp,3)
 Duel.SetPossibleOperationInfo(0,CATEGORY_TOHAND,nil,0,tp,LOCATION_DECK|LOCATION_GRAVE)
end
function s.thop(e,tp)
 local c=e:GetHandler()
 local ct=DarkMachine.Heads(DarkMachine.Coin(e,tp,3,false,false))
 if ct==0 then return end
 local g=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.thfilter),tp,LOCATION_DECK|LOCATION_GRAVE,0,nil)
 if #g==0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 local sg=g:Select(tp,1,math.min(ct,#g),nil)
 if #sg>0 and Duel.SendtoHand(sg,nil,REASON_EFFECT)>0 then
  local hg=sg:Filter(function(tc) return tc:IsLocation(LOCATION_HAND) and tc:IsControler(tp) end,nil)
  if #hg==0 then return end
  Duel.ConfirmCards(1-tp,hg)
  if ct==3 and c:IsFaceup() and c:IsRelateToEffect(e) then
   Duel.BreakEffect()
   c:UpdateAttack(700,RESET_EVENT|RESETS_STANDARD_DISABLE)
   c:UpdateDefense(700,RESET_EVENT|RESETS_STANDARD_DISABLE)
  end
 end
end
function s.protected(e,c) return c:IsFaceup() and s.seven(c) end
function s.countfilter(c) return c:IsFaceup() and s.seven(c) end
function s.cpcon(e,tp,eg,ep,ev,re,r,rp)
 return rp==1-tp and Duel.IsExistingMatchingCard(s.countfilter,tp,LOCATION_SZONE,0,2,nil)
end
function s.millfilter(c) return c:IsType(TYPE_SPELL|TYPE_TRAP) and c:IsAbleToGrave() end
function s.canchange(c,e)
 if not c:IsCanChangePosition() or c:IsImmuneToEffect(e) then return false end
 local pos=c:IsAttackPos() and POS_FACEUP_DEFENSE or POS_FACEUP_ATTACK
 --Native IsCanChangePosition checks Link status only; mirror active effect position masks.
 for _,te in ipairs({c:GetCardEffect(EFFECT_CANNOT_CHANGE_POS_E)}) do
  local val=te:GetValue()
  if type(val)=="function" then val=val(te,e) end
  if type(val)=="boolean" then val=val and 1 or 0 end
  val=val or 0
  if val==0 or (val&pos)~=0 then return false end
 end
 return true
end
function s.cptg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return s.canchange(e:GetHandler(),e) and Duel.IsExistingMatchingCard(s.millfilter,tp,LOCATION_DECK,0,1,nil) end
end
function s.cpop(e,tp,eg,ep,ev,re,r,rp)
 local c=e:GetHandler()
 if not c:IsRelateToEffect(e) or not c:IsFaceup() or Duel.ChangePosition(c,POS_FACEUP_DEFENSE,POS_FACEUP_DEFENSE,POS_FACEUP_ATTACK,POS_FACEUP_ATTACK)==0 then return end
 Duel.ChangeTargetCard(ev,Group.CreateGroup())
 Duel.ChangeChainOperation(ev,s.repop)
end
function s.repop(e,tp)
 local p=1-tp
 Duel.Hint(HINT_SELECTMSG,p,HINTMSG_TOGRAVE)
 local g=Duel.SelectMatchingCard(p,s.millfilter,p,LOCATION_DECK,0,1,1,nil)
 if #g>0 then Duel.SendtoGrave(g,REASON_EFFECT) end
end
function s.econ(e)
 return Duel.IsExistingMatchingCard(s.countfilter,e:GetHandlerPlayer(),LOCATION_SZONE,0,3,nil)
end
function s.efilter(e,re)
 local c=re and re:GetHandler()
 return c and c~=e:GetHandler() and not s.seven(c)
end
