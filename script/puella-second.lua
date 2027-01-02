-- Shared only by the three restored original Puella Magi Pendulum monsters.
PuellaSecond=PuellaSecond or {}
local P=PuellaSecond
P.PM=0xf72
P.MADOKA=0xf73
P.RIBBON=0x1901
function P.Base(c,id,max,pendcount,boost)
 c:EnableCounterPermit(COUNTER_SPELL,LOCATION_MZONE|LOCATION_PZONE)
 local lim=Effect.CreateEffect(c)
 lim:SetType(EFFECT_TYPE_SINGLE)
 lim:SetCode(EFFECT_COUNTER_LIMIT|COUNTER_SPELL)
 lim:SetValue(function(e)
  local tc=e:GetHandler()
  if tc:IsLocation(LOCATION_MZONE) then return max end
  if tc:IsLocation(LOCATION_PZONE) then return 1 end
  return 0
 end)
 c:RegisterEffect(lim)
 Pendulum.AddProcedure(c,false)
 local e=Effect.CreateEffect(c)
 e:SetDescription(1160)
 e:SetType(EFFECT_TYPE_ACTIVATE) e:SetCode(EVENT_FREE_CHAIN) e:SetRange(LOCATION_HAND)
 e:SetCategory(CATEGORY_COUNTER)
 e:SetTarget(function(e,tp,eg,ep,ev,re,r,rp,chk)
  if chk==0 then return true end
  Duel.SetOperationInfo(0,CATEGORY_COUNTER,nil,1,0,COUNTER_SPELL)
 end)
 e:SetOperation(function(e)
  local c=e:GetHandler()
  if c:IsRelateToEffect(e) then c:AddCounter(COUNTER_SPELL,1,true) end
 end)
 c:RegisterEffect(e)
 local e2=Effect.CreateEffect(c)
 e2:SetType(EFFECT_TYPE_IGNITION) e2:SetRange(LOCATION_PZONE)
 e2:SetCategory(CATEGORY_DESTROY)
 e2:SetCondition(function(e) return e:GetHandler():GetCounter(COUNTER_SPELL)==0 end)
 e2:SetTarget(function(e,tp,eg,ep,ev,re,r,rp,chk)
  if chk==0 then return e:GetHandler():IsDestructable() end
  Duel.SetOperationInfo(0,CATEGORY_DESTROY,e:GetHandler(),1,0,0)
 end)
 e2:SetOperation(function(e)
  local c=e:GetHandler()
  if c:IsRelateToEffect(e) then Duel.Destroy(c,REASON_EFFECT) end
 end)
 c:RegisterEffect(e2)
 if pendcount>0 then
  local e3=Effect.CreateEffect(c)
  e3:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_F) e3:SetCode(EVENT_SPSUMMON_SUCCESS)
  e3:SetCategory(CATEGORY_COUNTER)
  e3:SetCondition(function(e) return e:GetHandler():IsSummonType(SUMMON_TYPE_PENDULUM) end)
  e3:SetTarget(function(e,tp,eg,ep,ev,re,r,rp,chk)
   if chk==0 then return true end
   Duel.SetOperationInfo(0,CATEGORY_COUNTER,nil,pendcount,0,COUNTER_SPELL)
  end)
  e3:SetOperation(function(e)
   local c=e:GetHandler()
   if c:IsRelateToEffect(e) then c:AddCounter(COUNTER_SPELL,pendcount,true) end
  end)
  c:RegisterEffect(e3)
 end
 local e4=Effect.CreateEffect(c)
 e4:SetType(EFFECT_TYPE_SINGLE) e4:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 e4:SetCode(EFFECT_UPDATE_ATTACK) e4:SetRange(LOCATION_MZONE)
 e4:SetValue(function(e,c) return boost*c:GetCounter(COUNTER_SPELL) end)
 c:RegisterEffect(e4)
 local e5=e4:Clone()
 e5:SetCode(EFFECT_UPDATE_DEFENSE) c:RegisterEffect(e5)
 local e6=Effect.CreateEffect(c)
 e6:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O) e6:SetCode(EVENT_DESTROYED)
 e6:SetProperty(EFFECT_FLAG_DELAY) e6:SetCategory(CATEGORY_SEARCH)
 e6:SetCondition(function(e,tp,eg,ep,ev,re,r,rp)
  return e:GetHandler():IsReason(REASON_EFFECT|REASON_BATTLE)
 end)
 e6:SetTarget(function(e,tp,eg,ep,ev,re,r,rp,chk)
  if chk==0 then return Duel.IsExistingMatchingCard(P.SetFilter,tp,LOCATION_DECK,0,1,nil,id) end
  Duel.SetOperationInfo(0,CATEGORY_SEARCH,nil,1,tp,LOCATION_DECK)
 end)
 e6:SetOperation(function(e,tp)
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)
  local g=Duel.SelectMatchingCard(tp,P.SetFilter,tp,LOCATION_DECK,0,1,1,nil,id)
  if #g>0 then Duel.SSet(tp,g) end
 end)
 c:RegisterEffect(e6)
end
function P.SetFilter(c,id)
 return c:IsSpellTrap() and c:IsSSetable() and c:ListsCode(id)
end
function P.OneCounter(e,tp,eg,ep,ev,re,r,rp,chk)
 local c=e:GetHandler()
 if chk==0 then return c:IsCanRemoveCounter(tp,COUNTER_SPELL,1,REASON_COST) end
 c:RemoveCounter(tp,COUNTER_SPELL,1,REASON_COST)
end
function P.CountCost(e,tp,max)
 local c=e:GetHandler()
 local options={}
 for n=1,max do if c:IsCanRemoveCounter(tp,COUNTER_SPELL,n,REASON_COST) then options[#options+1]=n end end
 return options
end
function P.Pay(e,tp,opts)
 if #opts==0 then return false end
 local n=#opts==1 and opts[1] or Duel.AnnounceNumber(tp,table.unpack(opts))
 e:GetHandler():RemoveCounter(tp,COUNTER_SPELL,n,REASON_COST)
 e:SetLabel(n)
 return true
end
