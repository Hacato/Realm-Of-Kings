--Age of The Ashened
local s,id=GetID()
local OBSIDIM=3055018
local EMBERS=35035985
local VEIDOS_ENDLESS=8540986
local VEIDOS_ERUPTION=78783557
local VEIDOS_DORMANT=800000021
local WIN_REASON_AGE_OF_ASHENED=0x62
local DESTROYED_FLAG=id
local RESOLVED_FLAG=id+100
s.listed_names={OBSIDIM,EMBERS,VEIDOS_ENDLESS,VEIDOS_ERUPTION,VEIDOS_DORMANT}
s.listed_series={0x1a5}
function s.initial_effect(c)
 --Can activate the turn it was Set if Obsidim was destroyed this turn.
 local e0=Effect.CreateEffect(c)
 e0:SetType(EFFECT_TYPE_SINGLE)
 e0:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
 e0:SetCode(EFFECT_TRAP_ACT_IN_SET_TURN)
 e0:SetCondition(function(e) return Duel.GetFlagEffect(e:GetHandlerPlayer(),DESTROYED_FLAG)>0 end)
 c:RegisterEffect(e0)
 --Opponent may give control; draw, then give a DARK Pyro monster.
 local e1=Effect.CreateEffect(c)
 e1:SetDescription(aux.Stringid(id,0))
 e1:SetCategory(CATEGORY_CONTROL+CATEGORY_DRAW)
 e1:SetType(EFFECT_TYPE_ACTIVATE)
 e1:SetCode(EVENT_FREE_CHAIN)
 e1:SetTarget(s.target)
 e1:SetOperation(s.activate)
 c:RegisterEffect(e1)
 --Track destroyed Obsidim and consecutive attack declarations from duel start.
 aux.GlobalCheck(s,function()
  local ge=Effect.CreateEffect(c)
  ge:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
  ge:SetCode(EVENT_DESTROYED)
  ge:SetOperation(s.desop)
  Duel.RegisterEffect(ge,0)
  local ge2=Effect.CreateEffect(c)
  ge2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
  ge2:SetCode(EVENT_PHASE_START|PHASE_BATTLE_START)
  ge2:SetOperation(function() s.last_attacker=nil s.attack_count=0 end)
  Duel.RegisterEffect(ge2,0)
  local ge3=Effect.CreateEffect(c)
  ge3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
  ge3:SetCode(EVENT_ATTACK_ANNOUNCE)
  ge3:SetOperation(s.attackop)
  Duel.RegisterEffect(ge3,0)
  local ge4=Effect.CreateEffect(c)
  ge4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
  ge4:SetCode(EVENT_BATTLE_DESTROYING)
  ge4:SetOperation(s.winop)
  Duel.RegisterEffect(ge4,0)
 end)
end
function s.desop(e,tp,eg,ep,ev,re,r,rp)
 if eg:IsExists(Card.IsCode,1,nil,OBSIDIM) then
  for p=0,1 do
   if Duel.GetFlagEffect(p,DESTROYED_FLAG)==0 then
    Duel.RegisterFlagEffect(p,DESTROYED_FLAG,RESET_PHASE|PHASE_END,0,1)
   end
  end
 end
end
function s.givefilter(c)
 return c:IsControlerCanBeChanged()
end
function s.givepyro(c)
 return c:IsFaceup() and c:IsAttribute(ATTRIBUTE_DARK) and c:IsRace(RACE_PYRO) and c:IsControlerCanBeChanged()
end
function s.isveidos(c)
 return c:IsCode(VEIDOS_ENDLESS,VEIDOS_ERUPTION,VEIDOS_DORMANT)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then
  return Duel.IsPlayerCanDraw(tp,2) or (Duel.GetLocationCount(tp,LOCATION_MZONE)>0
   and Duel.IsPlayerCanDraw(1-tp,1)
   and Duel.IsExistingMatchingCard(s.givefilter,tp,0,LOCATION_MZONE,1,nil))
 end
 Duel.SetPossibleOperationInfo(0,CATEGORY_CONTROL,nil,1,1-tp,LOCATION_MZONE)
 Duel.SetPossibleOperationInfo(0,CATEGORY_CONTROL,nil,1,tp,LOCATION_MZONE)
 Duel.SetPossibleOperationInfo(0,CATEGORY_DRAW,nil,0,tp,2)
 Duel.SetPossibleOperationInfo(0,CATEGORY_DRAW,nil,0,1-tp,1)
end
function s.activate(e,tp,eg,ep,ev,re,r,rp)
 local handed=false
 if Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsPlayerCanDraw(1-tp,1)
  and Duel.IsExistingMatchingCard(s.givefilter,tp,0,LOCATION_MZONE,1,nil)
  and Duel.SelectYesNo(1-tp,aux.Stringid(id,1)) then
  Duel.Hint(HINT_SELECTMSG,1-tp,HINTMSG_CONTROL)
  local g=Duel.SelectMatchingCard(1-tp,s.givefilter,1-tp,LOCATION_MZONE,0,1,1,nil)
  if #g>0 and Duel.GetControl(g,tp)>0 then
   handed=true
   Duel.BreakEffect()
   Duel.Draw(1-tp,1,REASON_EFFECT)
  end
 end
 if not handed then Duel.Draw(tp,2,REASON_EFFECT) end
 --Give control after the draw, as part of this effect's resolution, not a cost.
 if Duel.GetLocationCount(1-tp,LOCATION_MZONE)>0
  and Duel.IsExistingMatchingCard(s.givepyro,tp,LOCATION_MZONE,0,1,nil) then
  Duel.BreakEffect()
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONTROL)
  local g=Duel.SelectMatchingCard(tp,s.givepyro,tp,LOCATION_MZONE,0,1,1,nil)
  local tc=g:GetFirst()
  if tc and Duel.GetControl(tc,1-tp)>0 and s.isveidos(tc) then
   local e2=Effect.CreateEffect(e:GetHandler())
   e2:SetDescription(aux.Stringid(id,2))
   e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
   e2:SetCode(EVENT_PHASE+PHASE_END)
   e2:SetCountLimit(1)
   e2:SetReset(RESET_PHASE|PHASE_END)
   e2:SetOperation(s.placeop)
   Duel.RegisterEffect(e2,tp)
  end
 end
 --Only for the remainder of this turn.
 Duel.RegisterFlagEffect(tp,RESOLVED_FLAG,RESET_PHASE|PHASE_END,0,1)
end
function s.placefilter(c)
 return c:IsCode(OBSIDIM) and (not c:IsLocation(LOCATION_REMOVED) or c:IsFaceup())
end
function s.placeop(e,tp)
 local g=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.placefilter),tp,LOCATION_DECK+LOCATION_GRAVE+LOCATION_REMOVED,0,nil)
 if #g==0 then return end
 Duel.Hint(HINT_CARD,0,id)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOFIELD)
 local tc=g:Select(tp,1,1,nil):GetFirst()
 if tc then Duel.PlaceFieldSpell(tc,tp,tp) end
end
function s.attackop(e,tp,eg,ep,ev,re,r,rp)
 local ac=Duel.GetAttacker()
 if not ac then return end
 local fid=ac:GetFieldID()
 local turn=Duel.GetTurnCount()
 if s.last_attacker==fid and s.last_turn==turn then
  s.attack_count=(s.attack_count or 0)+1
 else
  s.attack_count=1
 end
 s.last_attacker=fid
 s.last_turn=turn
end
function s.winop(e,tp,eg,ep,ev,re,r,rp)
 local ac=Duel.GetAttacker()
 local tc=Duel.GetAttackTarget()
 if ac and tc and ac:IsCode(EMBERS) and tc:IsCode(VEIDOS_ENDLESS)
  and ac:IsControler(Duel.GetTurnPlayer()) and eg:IsContains(ac)
  and tc:IsReason(REASON_BATTLE) and ac:GetFieldID()==s.last_attacker
  and Duel.GetTurnCount()==s.last_turn and s.attack_count==2
  and Duel.GetFlagEffect(ac:GetControler(),RESOLVED_FLAG)>0 then
  Duel.Hint(HINT_CARD,0,id)
  Duel.Win(ac:GetControler(),WIN_REASON_AGE_OF_ASHENED)
 end
end
