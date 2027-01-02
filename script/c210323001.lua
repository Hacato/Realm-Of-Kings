-- The Plana Dimension
-- Restored from the original archive; stock Cubic scripts unchanged.
local s,id=GetID()
function s.initial_effect(c)
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_ACTIVATE)
 e1:SetCode(EVENT_FREE_CHAIN)
 c:RegisterEffect(e1)
 --Once per battle, during damage calculation of your attacking Cubic.
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,0))
 e2:SetCategory(CATEGORY_TOGRAVE|CATEGORY_ATKCHANGE)
 e2:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_O)
 e2:SetCode(EVENT_PRE_DAMAGE_CALCULATE)
 e2:SetRange(LOCATION_FZONE)
 e2:SetCondition(s.tgcon)
 e2:SetTarget(s.tgtg)
 e2:SetOperation(s.tgop)
 c:RegisterEffect(e2)
 --After a Cubic effect searches a not-yet-Special-Summoned-name Nomi,
 --allow one of those monsters to perform its own actual procedure.
 local e3=Effect.CreateEffect(c)
 e3:SetDescription(aux.Stringid(id,1))
 e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
 e3:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_O)
 e3:SetProperty(EFFECT_FLAG_DELAY|EFFECT_FLAG_DAMAGE_STEP)
 e3:SetCode(EVENT_TO_HAND)
 e3:SetRange(LOCATION_FZONE)
 e3:SetCondition(s.spcon)
 e3:SetTarget(s.sptg)
 e3:SetOperation(s.spop)
 c:RegisterEffect(e3)
 --Recover a Cubic monster sent from field by a Cubic or opposing effect.
 local e4=Effect.CreateEffect(c)
 e4:SetDescription(aux.Stringid(id,2))
 e4:SetCategory(CATEGORY_TOHAND)
 e4:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_O)
 e4:SetProperty(EFFECT_FLAG_DELAY|EFFECT_FLAG_CARD_TARGET|EFFECT_FLAG_DAMAGE_STEP)
 e4:SetCode(EVENT_TO_GRAVE)
 e4:SetRange(LOCATION_FZONE)
 e4:SetCondition(s.thcon)
 e4:SetTarget(s.thtg)
 e4:SetOperation(s.thop)
 c:RegisterEffect(e4)
 --Track Special Summons for both players, even before this Field Spell
 --is activated; no alteration to stock tables or native rules.
 aux.GlobalCheck(s,function()
  s.names={[0]={},[1]={}}
  local ge=Effect.CreateEffect(c)
  ge:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
  ge:SetCode(EVENT_SPSUMMON_SUCCESS)
  ge:SetOperation(s.checkop)
  Duel.RegisterEffect(ge,0)
  aux.AddValuesReset(function() s.names={[0]={},[1]={}} end)
 end)
end
s.listed_series={SET_CUBIC}
function s.checkop(e,tp,eg)
 for tc in eg:Iter() do
  local p=tc:GetSummonPlayer()
  if s.names[p] then
   for _,code in ipairs({tc:GetCode()}) do s.names[p][code]=true end
  end
 end
end
function s.newname(c,tp)
 for _,code in ipairs({c:GetCode()}) do
  if s.names[tp][code] then return false end
 end
 return true
end
function s.tgfilter(c)
 return c:IsSetCard(SET_CUBIC) and c:IsAbleToGrave()
end
function s.tgcon(e,tp)
 local a,d=Duel.GetAttacker(),Duel.GetAttackTarget()
 return e:GetHandler():GetFlagEffect(id)==0 and a and d and a:IsControler(tp) and a:IsFaceup()
  and a:IsSetCard(SET_CUBIC) and d:IsControler(1-tp) and d:IsFaceup()
end
function s.tgtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.tgfilter,tp,LOCATION_HAND|LOCATION_DECK,0,1,nil) end
 e:GetHandler():RegisterFlagEffect(id,RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_DAMAGE,0,1)
 Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_HAND|LOCATION_DECK)
 Duel.SetPossibleOperationInfo(0,CATEGORY_ATKCHANGE,Duel.GetAttackTarget(),1,1-tp,0)
end
function s.tgop(e,tp)
 if not e:GetHandler():IsRelateToEffect(e) then return end
 local d=Duel.GetAttackTarget()
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
 local g=Duel.SelectMatchingCard(tp,s.tgfilter,tp,LOCATION_HAND|LOCATION_DECK,0,1,1,nil)
 local tc=g:GetFirst()
 if not tc or Duel.SendtoGrave(tc,REASON_EFFECT)==0 or not tc:IsLocation(LOCATION_GRAVE) then return end
 if d and d:IsFaceup() and d:IsRelateToBattle() and Duel.SelectYesNo(tp,aux.Stringid(id,3)) then
  local e1=Effect.CreateEffect(e:GetHandler())
  e1:SetType(EFFECT_TYPE_SINGLE)
  e1:SetCode(EFFECT_SET_ATTACK_FINAL)
  e1:SetValue(0)
  e1:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_DAMAGE_CAL)
  d:RegisterEffect(e1)
 end
end
function s.spfilter(c,tp)
 return c:IsControler(tp) and c:IsOwner(tp) and c:IsLocation(LOCATION_HAND) and c:IsPreviousLocation(LOCATION_DECK)
  and c:IsPreviousControler(tp) and c:IsReason(REASON_EFFECT) and c:IsSetCard(SET_CUBIC)
  and c:IsMonster() and not c:IsSummonableCard() and s.newname(c,tp)
  and c:IsSpecialSummonable(0)
end
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
 return re and re:GetHandler():IsSetCard(SET_CUBIC) and eg:IsExists(s.spfilter,1,nil,tp)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return eg:IsExists(s.spfilter,1,nil,tp) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND)
end
function s.spop(e,tp,eg)
 if not e:GetHandler():IsRelateToEffect(e) then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local g=eg:FilterSelect(tp,s.spfilter,1,1,nil,tp)
 if #g>0 then Duel.SpecialSummonRule(tp,g:GetFirst()) end
end
function s.thfilter(c,e,tp)
 if not (c:IsControler(tp) and c:IsOwner(tp) and c:IsLocation(LOCATION_GRAVE) and c:IsPreviousLocation(LOCATION_ONFIELD)
  and c:IsMonster() and c:IsSetCard(SET_CUBIC) and c:IsReason(REASON_EFFECT)
  and c:IsAbleToHand() and c:IsCanBeEffectTarget(e)) then return false end
 local re=c:GetReasonEffect()
 return c:GetReasonPlayer()==1-tp or (re and re:GetHandler():IsSetCard(SET_CUBIC))
end
function s.thcon(e,tp,eg)
 return eg:IsExists(s.thfilter,1,nil,e,tp)
end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return eg:IsContains(chkc) and s.thfilter(chkc,e,tp) end
 if chk==0 then return eg:IsExists(s.thfilter,1,nil,e,tp) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 local g=eg:FilterSelect(tp,s.thfilter,1,1,nil,e,tp)
 Duel.SetTargetCard(g)
 Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,tp,LOCATION_GRAVE)
end
function s.thop(e,tp)
 if not e:GetHandler():IsRelateToEffect(e) then return end
 local tc=Duel.GetFirstTarget()
 if tc and tc:IsRelateToEffect(e) and Duel.SendtoHand(tc,nil,REASON_EFFECT)>0 and tc:IsLocation(LOCATION_HAND) then
  Duel.ConfirmCards(1-tp,tc)
 end
end
