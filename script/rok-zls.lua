-- Shared Zombieland Saga mechanics.
if not ROK_ZLS then
 ROK_ZLS={}
 local z=ROK_ZLS
 z.SET=0x987
 z.IDOL=0x1987
 z.FIELD=99870080
 z.TAX=99870900
 z.COUNTER=99870999
 function z.idol(c) return c:IsSetCard(z.IDOL) and c:IsMonsterCard() end
 function z.faceidol(c) return c:IsFaceup() and z.idol(c) end
 function z.party(c) return c:IsFaceup() and c:IsSetCard(z.SET) end
 function z.field(tp)
  local c=Duel.GetFieldCard(tp,LOCATION_FZONE,0)
  return c and c:IsFaceup() and c:IsCode(z.FIELD) and not c:IsDisabled()
 end
 function z.idolcount(tp)
  return Duel.GetMatchingGroupCount(z.faceidol,tp,LOCATION_MZONE+LOCATION_SZONE,0,nil)
 end
 function z.distinct(tp)
  return Duel.GetMatchingGroup(z.faceidol,tp,LOCATION_MZONE+LOCATION_SZONE,0,nil):GetClassCount(Card.GetCode)
 end
 function z.capacity(tp)
  return z.field(tp) and math.max(0,7-z.idolcount(tp)) or 10
 end
 function z.mainfull(tp)
  for seq=0,4 do if not Duel.GetFieldCard(tp,LOCATION_MZONE,seq) then return false end end return true
 end
 function z.place(c,tp,source)
  if not c or c:IsForbidden() or Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 or z.capacity(tp)<=0 then return false end
  if not Duel.MoveToField(c,tp,tp,LOCATION_SZONE,POS_FACEUP,true) then return false end
  local e=Effect.CreateEffect(source)
  e:SetType(EFFECT_TYPE_SINGLE)
  e:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
  e:SetCode(EFFECT_CHANGE_TYPE)
  e:SetValue(TYPE_TRAP+TYPE_CONTINUOUS)
  e:SetReset((RESET_EVENT+RESETS_STANDARD)&~RESET_TURN_SET)
  c:RegisterEffect(e)
  return true
 end
 function z.canplace(c,tp) return z.idol(c) and not c:IsForbidden() and c:CheckUniqueOnField(tp) end
 function z.canperform(c,e,tp,fromhand)
  if z.capacity(tp)<=0 then return false end
  if Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then return c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
  return z.mainfull(tp) and (fromhand or z.field(tp)) and Duel.GetLocationCount(tp,LOCATION_SZONE)>0 and c:IsMonsterCard() and not c:IsForbidden()
 end
 function z.perform(c,e,tp,fromhand)
  if z.capacity(tp)<=0 then return false end
  if Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then return Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)>0 end
  if z.mainfull(tp) and (fromhand or z.field(tp)) then return z.place(c,tp,e:GetHandler()) end
  return false
 end
 function z.pair(sg) return sg:GetClassCount(Card.GetCode)==#sg end
 function z.searchfilter(c,code) return c:IsMonster() and c:IsSetCard(z.SET) and not c:IsCode(code) and c:IsAbleToHand() end
 function z.search(tp,code,source)
  if not Duel.IsExistingMatchingCard(z.searchfilter,tp,LOCATION_DECK,0,1,nil,code) or not Duel.SelectYesNo(tp,aux.Stringid(source,3)) then return end
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
  local g=Duel.SelectMatchingCard(tp,z.searchfilter,tp,LOCATION_DECK,0,1,1,nil,code)
  if #g>0 then Duel.SendtoHand(g,nil,REASON_EFFECT) Duel.ConfirmCards(1-tp,g) end
 end
 function z.taxon(e)
  local c=e:GetHandler()
  return c:IsFaceup() and (c:IsLocation(LOCATION_MZONE) or (c:IsLocation(LOCATION_SZONE) and c:IsType(TYPE_CONTINUOUS) and c:IsType(TYPE_TRAP)))
 end
 function z.numtax(tp,i) return #{Duel.GetPlayerEffect(tp,z.TAX+i)} end
 function z.posfilter(c) return c:IsFaceup() and c:IsAttackPos() and c:IsCanChangePosition() and not c:IsType(TYPE_LINK) end
 function z.deckfilter(c) return c:IsAbleToDeckAsCost() end
 function z.banishfilter(c) return c:IsSpellTrap() and c:IsAbleToRemoveAsCost() end
 function z.disfilter(c) return c:IsDiscardable(REASON_COST) end
 function z.gravefilter(c) return c:IsAbleToGraveAsCost() and c:IsMonster() end
 function z.handfilter(c) return c:IsAbleToHandAsCost() and c:IsMonster() and not c:IsType(TYPE_TOKEN) end
 function z.paygroup(tp,n,f,location,hint)
  if n<=0 then return Group.CreateGroup() end
  if not Duel.IsExistingMatchingCard(f,tp,location,0,n,nil) then return nil end
  Duel.Hint(HINT_SELECTMSG,tp,hint)
  return Duel.SelectMatchingCard(tp,f,tp,location,0,n,n,nil)
 end
 function z.tax(c,i)
  local marker=Effect.CreateEffect(c)
  marker:SetType(EFFECT_TYPE_FIELD)
  marker:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
  marker:SetCode(z.TAX+i)
  marker:SetRange(LOCATION_MZONE+LOCATION_SZONE)
  marker:SetTargetRange(0,1)
  marker:SetCondition(z.taxon)
  c:RegisterEffect(marker)
  if i==5 then return end -- deck additions are handled immediately before resolution below.
  local e=marker:Clone()
  if i==2 then
   e:SetCode(EFFECT_ATTACK_COST)
   e:SetCost(function(e,c,tp) return Duel.CheckLPCost(tp,z.numtax(tp,i)*500) end)
   e:SetOperation(function(e,tp) Duel.PayLPCost(tp,500) Duel.AttackCostPaid() end)
  elseif i==6 or i==7 then
   e:SetType(EFFECT_TYPE_FIELD)
   e:SetProperty(0)
   e:SetCode(EFFECT_SPSUMMON_COST)
   e:SetTargetRange(0,i==6 and LOCATION_DECK or LOCATION_GRAVE)
   e:SetCost(function(e,tc,tp) return tp==e:GetHandlerPlayer() or Duel.IsExistingMatchingCard(i==6 and z.gravefilter or z.handfilter,tp,LOCATION_MZONE,0,z.numtax(tp,i),nil) end)
   e:SetOperation(function(e,tp)
    if tp==e:GetHandlerPlayer() then return end
    local g=z.paygroup(tp,1,i==6 and z.gravefilter or z.handfilter,LOCATION_MZONE,i==6 and HINTMSG_TOGRAVE or HINTMSG_RTOHAND)
    if g then if i==6 then Duel.SendtoGrave(g,REASON_COST) else Duel.SendtoHand(g,nil,REASON_COST) end end
   end)
  else
   e:SetCode(EFFECT_ACTIVATE_COST)
   e:SetTarget(function(e,te,tp)
    local rc=te:GetHandler()
    if i==1 then return te:IsMonsterEffect() and rc:IsLocation(LOCATION_MZONE) and rc:IsFaceup()
    elseif i==3 then return te:IsMonsterEffect() and rc:IsLocation(LOCATION_HAND)
    elseif i==4 then return te:IsSpellTrapEffect() and rc:IsLocation(LOCATION_GRAVE) end
    return false
   end)
   local f=i==1 and z.posfilter or i==3 and z.deckfilter or z.banishfilter
   local loc=i==4 and LOCATION_SZONE or LOCATION_MZONE
   e:SetCost(function(e,te,tp) return Duel.IsExistingMatchingCard(f,tp,loc,0,z.numtax(tp,i),nil) end)
   e:SetOperation(function(e,tp)
    local g=z.paygroup(tp,1,f,loc,i==1 and HINTMSG_POSCHANGE or i==3 and HINTMSG_TODECK or HINTMSG_REMOVE)
    if g then
     if i==1 then Duel.ChangePosition(g,POS_FACEUP_DEFENSE)
     elseif i==3 then Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_COST)
     else Duel.Remove(g,POS_FACEUP,REASON_COST) end
    end
   end)
  end
  c:RegisterEffect(e)
 end
 function z.payadd(tp)
  local n=z.numtax(tp,5)
  if n==0 then return true end
  if not Duel.IsExistingMatchingCard(z.disfilter,tp,LOCATION_HAND,0,n,nil) then return false end
  return Duel.DiscardHand(tp,z.disfilter,n,n,REASON_COST+REASON_DISCARD)==n
 end
 function z.init()
  if z.loaded then return end
  z.loaded=true
  Duel.AddCustomActivityCounter(z.COUNTER,ACTIVITY_SPSUMMON,function(c) return not c:IsSetCard(z.SET) end)
  -- Yugiri's wording taxes actual Deck-to-hand card-effect actions, not
  -- the normal draw for turn or merely activating a possible search.
  local draw=Duel.Draw
  Duel.Draw=function(tp,n,reason,...)
   if n>0 and (reason&REASON_EFFECT)>0 and not z.payadd(tp) then return 0 end
   return draw(tp,n,reason,...)
  end
  local tohand=Duel.SendtoHand
  Duel.SendtoHand=function(cards,p,reason,...)
   if (reason&REASON_EFFECT)==0 then return tohand(cards,p,reason,...) end
   local g=type(cards)=='Card' and Group.FromCards(cards) or cards
   if not g then return tohand(cards,p,reason,...) end
   local remove=Group.CreateGroup()
   for tp=0,1 do
    if z.numtax(tp,5)>0 then
     local sg=g:Filter(function(tc) return tc:IsLocation(LOCATION_DECK) and tc:IsControler(tp) and (p==nil and tc:IsOwner(tp) or p==tp) end,nil)
     if #sg>0 and not z.payadd(tp) then remove:Merge(sg) end
    end
   end
   if #remove>0 then local remain=g-remove if #remain==0 then return 0 end return tohand(remain,p,reason,...) end
   return tohand(cards,p,reason,...)
  end
 end
 function z.idol_init(c,id,i)
  z.init()
  local a=Effect.CreateEffect(c)
  a:SetType(EFFECT_TYPE_SINGLE)
  a:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
  a:SetCode(EFFECT_CANNOT_SUMMON)
  c:RegisterEffect(a)
  a=a:Clone()
  a:SetCode(EFFECT_CANNOT_MSET)
  c:RegisterEffect(a)
  local b=Effect.CreateEffect(c)
  b:SetType(EFFECT_TYPE_SINGLE)
  b:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
  b:SetCode(EFFECT_SPSUMMON_CONDITION)
  b:SetValue(function(e,re,sp,st) return re and re:GetCode()~=EFFECT_SPSUMMON_PROC and re:GetCode()~=EFFECT_SPSUMMON_PROC_G and (st&SUMMON_TYPE_PENDULUM)~=SUMMON_TYPE_PENDULUM end)
  c:RegisterEffect(b)
  z.tax(c,i)
  local h=Effect.CreateEffect(c)
  h:SetDescription(aux.Stringid(id,0))
  h:SetType(EFFECT_TYPE_IGNITION)
  h:SetRange(LOCATION_HAND)
  h:SetCategory(CATEGORY_SPECIAL_SUMMON)
  h:SetCountLimit(1,id)
  h:SetCondition(function(e,tp) return Duel.GetFieldGroupCount(tp,0,LOCATION_MZONE)>0 end)
  h:SetCost(function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.IsPlayerCanDiscardDeckAsCost(tp,1) end Duel.DiscardDeck(tp,1,REASON_COST) end)
  h:SetTarget(function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return z.canperform(e:GetHandler(),e,tp,true) end end)
  h:SetOperation(function(e,tp) if e:GetHandler():IsRelateToEffect(e) then z.perform(e:GetHandler(),e,tp,true) end end)
  c:RegisterEffect(h)
  local d=Effect.CreateEffect(c)
  d:SetDescription(aux.Stringid(id,1))
  d:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
  d:SetCode(EVENT_TO_GRAVE)
  d:SetProperty(EFFECT_FLAG_DELAY)
  d:SetCategory(CATEGORY_SPECIAL_SUMMON)
  d:SetCountLimit(1,{id,1})
  d:SetCondition(function(e) return e:GetHandler():IsPreviousLocation(LOCATION_DECK) end)
  d:SetTarget(function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return z.canperform(e:GetHandler(),e,tp,false) end end)
  d:SetOperation(function(e,tp) if e:GetHandler():IsRelateToEffect(e) then z.perform(e:GetHandler(),e,tp,false) end end)
  c:RegisterEffect(d)
  local g=Effect.CreateEffect(c)
  g:SetDescription(aux.Stringid(id,2))
  g:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
  g:SetCode(EVENT_TO_GRAVE)
  g:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_DAMAGE_STEP)
  g:SetCategory(CATEGORY_DECKDES+CATEGORY_TOHAND+CATEGORY_SEARCH)
  g:SetCountLimit(1,{id,2})
  g:SetCondition(function(e) local tc=e:GetHandler() return tc:IsPreviousLocation(LOCATION_ONFIELD) and tc:IsPreviousPosition(POS_FACEUP) end)
  g:SetTarget(function(e,tp,eg,ep,ev,re,r,rp,chk)
   if chk==0 then return Duel.IsPlayerCanDiscardDeck(1-tp,1) end
   Duel.SetOperationInfo(0,CATEGORY_DECKDES,nil,0,1-tp,1)
   Duel.SetPossibleOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
  end)
  g:SetOperation(function(e,tp)
   if Duel.DiscardDeck(1-tp,1,REASON_EFFECT)>0 then
    local sg=Duel.GetOperatedGroup()
    if sg:IsExists(Card.IsMonster,1,nil) then z.search(tp,id,id) end
   end
  end)
  c:RegisterEffect(g)
 end
end
