-- Opt-in five-piece Maximum procedure for Infinite Track Wyrm Draco only.
-- No global Maximum procedure replacement. Native standard flags + explicit zones.
if ROKMaximum5 then return end
ROKMaximum5={}
local M=ROKMaximum5
M.core=800000557
M.codes={800000555,800000556,800000557,800000558,800000559}
M.sidecodes={800000555,800000556,800000558,800000559}
M.links={}
M.units={}
M.protected=EFFECT_FLAG_UNCOPYABLE|EFFECT_FLAG_CANNOT_DISABLE
function M.ispart(c)
 return c and c:IsOriginalCode(table.unpack(M.codes))
end
function M.inmode(c)
 return c:IsLocation(LOCATION_MZONE) and c:IsFaceup() and c:IsMaximumMode() and M.links[c]~=nil
end
function M.unit(c) return M.links[c] end
function M.center(c) local u=M.unit(c) return u and u.center end
function M.modecon(e) return M.inmode(e:GetHandler()) end
function M.corecon(e) local c=e:GetHandler() return M.inmode(c) and c:IsMaximumModeCenter() end
function M.sidecon(e) local c=e:GetHandler() return M.inmode(c) and c:IsMaximumModeSide() end
function M.field(tp) return Duel.IsExistingMatchingCard(Card.IsFaceup,tp,LOCATION_FZONE,0,1,nil) end
function M.locked(e,c) return not M.inmode(c) end
function M.member(c) return M.inmode(c) end
function M.add(c,code,val,cond)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_SINGLE)
 e:SetProperty(M.protected|EFFECT_FLAG_SINGLE_RANGE)
 e:SetRange(LOCATION_MZONE)
 e:SetCode(code)
 e:SetCondition(cond or M.modecon)
 if val~=nil then e:SetValue(val) end
 c:RegisterEffect(e)
 return e
end
function M.common(c,side)
 M.add(c,EFFECT_CANNOT_CHANGE_POSITION,1)
 M.add(c,EFFECT_CANNOT_CHANGE_POS_E,1)
 M.add(c,EFFECT_CANNOT_TURN_SET,1)
 M.add(c,EFFECT_CANNOT_BE_MATERIAL,function(e,sc,sumtype,tp) return tp==e:GetHandlerPlayer() end)
 M.add(c,EFFECT_UPDATE_DEFENSE,-1000000)
 -- Opponent trap destruction protection applies to the full assembled unit.
 local e=M.add(c,EFFECT_INDESTRUCTABLE_EFFECT,function(e,re,rp) return re and re:IsActiveType(TYPE_TRAP) and rp~=e:GetHandlerPlayer() end)
 e:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 if side then
  M.add(c,EFFECT_CANNOT_ATTACK,1)
  M.add(c,EFFECT_CANNOT_BE_BATTLE_TARGET,aux.imval1)
  M.add(c,EFFECT_CANNOT_TRIGGER,1)
  M.add(c,EFFECT_SET_BASE_ATTACK,function(e) return 3500 end)
  M.add(c,EFFECT_SET_ATTACK_FINAL,function(e) local tc=M.center(e:GetHandler()) return tc and tc:GetAttack() or 3500 end)
  M.add(c,EFFECT_CHANGE_LEVEL,function(e) local tc=M.center(e:GetHandler()) return tc and tc:GetLevel() or 10 end)
  M.add(c,EFFECT_CHANGE_CODE,function(e) local tc=M.center(e:GetHandler()) return tc and tc:GetCode() or M.core end)
  M.add(c,EFFECT_CHANGE_RACE,function(e) local tc=M.center(e:GetHandler()) return tc and tc:GetRace() or RACE_WYRM end)
  M.add(c,EFFECT_CHANGE_ATTRIBUTE,function(e) local tc=M.center(e:GetHandler()) return tc and tc:GetAttribute() or ATTRIBUTE_EARTH end)
 else
  M.add(c,EFFECT_SET_BASE_ATTACK,3500)
  M.add(c,EFFECT_CANNOT_ATTACK_ANNOUNCE,1,function(e) return M.corecon(e) and e:GetHandler():GetAttackAnnouncedCount()>0 end)
  -- The printed prohibition is on the controlling player's own tributes.
  local rel=Effect.CreateEffect(c)
  rel:SetType(EFFECT_TYPE_FIELD)
  rel:SetProperty(M.protected|EFFECT_FLAG_PLAYER_TARGET)
  rel:SetCode(EFFECT_CANNOT_RELEASE)
  rel:SetRange(LOCATION_MZONE)
  rel:SetTargetRange(1,0)
  rel:SetCondition(M.corecon)
  rel:SetTarget(function(e,tc,tp) return M.links[tc]~=nil and M.links[tc]==M.unit(e:GetHandler()) end)
  c:RegisterEffect(rel)
  -- Shared player restrictions persist while assembled, even if card effects are negated.
  for _,code in ipairs({EFFECT_CANNOT_SUMMON,EFFECT_CANNOT_SPECIAL_SUMMON,EFFECT_CANNOT_MSET,EFFECT_CANNOT_FLIP_SUMMON}) do
   local e=Effect.CreateEffect(c)
   e:SetType(EFFECT_TYPE_FIELD)
   e:SetProperty(M.protected|EFFECT_FLAG_PLAYER_TARGET)
   e:SetCode(code)
   e:SetRange(LOCATION_MZONE)
   e:SetTargetRange(1,0)
   e:SetCondition(M.corecon)
   e:SetTarget(function(e,tc) return not (tc and M.inmode(tc)) end)
   c:RegisterEffect(e)
  end
 end
end
function M.available(e,c)
 local tp=c:GetControler()
 local all=Duel.GetFieldGroup(tp,LOCATION_MZONE,0)
 if Duel.GetMZoneCount(tp,all,tp,LOCATION_REASON_TOFIELD,0x1f)<5 then return false end
 if Duel.GetCustomActivityCount(M.core,tp,ACTIVITY_SPSUMMON)>0 then return false end
 if not c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_MAXIMUM,tp,false,false,POS_FACEUP_ATTACK) then return false end
 for _,id in ipairs(M.sidecodes) do
  if not Duel.IsExistingMatchingCard(Card.IsOriginalCode,tp,LOCATION_HAND,0,1,nil,id) then return false end
 end
 return true
end
function M.condition(e,c)
 if not c then return true end
 return M.available(e,c)
end
function M.select(c,tp)
 local g=Group.CreateGroup()
 local cards={}
 for i,id in ipairs(M.codes) do
  if id==M.core then cards[i]=c
  else
   Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
   local mg=Duel.GetMatchingGroup(Card.IsOriginalCode,tp,LOCATION_HAND,0,nil,id)
   if #mg==0 then return nil end
   local tc=mg:Select(tp,1,1,nil):GetFirst()
   if not tc then return nil end
   cards[i]=tc
  end
  g:AddCard(cards[i])
 end
 return cards,g
end
function M.flag(tc,center)
 local base=RESET_EVENT+RESETS_STANDARD-RESET_TOFIELD
 local pre=RESET_EVENT+RESETS_STANDARD-RESET_TOFIELD-RESET_TOGRAVE-RESET_LEAVE
 if tc==center then
  tc:RegisterFlagEffect(FLAG_MAXIMUM_CENTER,base,0,1)
  tc:RegisterFlagEffect(FLAG_MAXIMUM_CENTER_PREONFIELD,pre,0,1)
 else
  tc:RegisterFlagEffect(FLAG_MAXIMUM_SIDE,base,0,1)
  tc:RegisterFlagEffect(FLAG_MAXIMUM_SIDE_PREONFIELD,pre,0,1)
  tc:RegisterFlagEffect(FLAG_MAXIMUM_SIDE_RELATION+center:GetCardID(),pre,0,1)
 end
end
function M.operation(e,tp,eg,ep,ev,re,r,rp,c)
 if not c then return end
 local cards,g=M.select(c,tp)
 if not cards then return end
 local old=Duel.GetFieldGroup(tp,LOCATION_MZONE,0)
 Duel.SendtoGrave(old,REASON_RULE)
 -- Place each of the five into exact physical main zones; native standard forced
 -- zones cannot see flags until all placements finish.
 for i,tc in ipairs(cards) do
  if not Duel.MoveToField(tc,tp,tp,LOCATION_MZONE,POS_FACEUP_ATTACK,true,1<<(i-1)) then
   local bad=g:Filter(Card.IsLocation,nil,LOCATION_MZONE)
   if #bad>0 then Duel.SendtoGrave(bad,REASON_RULE) end
   return
  end
 end
 local unit={center=c,cards=cards,player=tp,active=true}
 M.units[unit]=true
 for _,tc in ipairs(cards) do M.flag(tc,c) M.links[tc]=unit end
 -- Extra Deck lock lasts until end of turn even if Maximum is removed.
 local lock=Effect.CreateEffect(c)
 lock:SetType(EFFECT_TYPE_FIELD)
 lock:SetProperty(EFFECT_FLAG_PLAYER_TARGET|M.protected)
 lock:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
 lock:SetTargetRange(1,0)
 lock:SetTarget(function(e,tc) return tc:IsLocation(LOCATION_EXTRA) end)
 lock:SetReset(RESET_PHASE|PHASE_END)
 Duel.RegisterEffect(lock,tp)
end
function M.operation_cleanup(unit,removed)
 if not unit.active then return end
 unit.active=false
 M.units[unit]=nil
 local loc=removed:GetLocation()
 local pos=removed:GetPosition()
 local rest=Group.CreateGroup()
 for _,tc in ipairs(unit.cards) do
  M.links[tc]=nil
  if tc~=removed and tc:IsLocation(LOCATION_MZONE) then rest:AddCard(tc) end
 end
 if #rest==0 then return end
 -- Remaining components follow the removed piece by rule; do not preserve
 -- original targeting/temporary-return effects or fabricate a shared effect count.
 if loc==LOCATION_HAND then Duel.SendtoHand(rest,nil,REASON_RULE)
 elseif loc==LOCATION_DECK or loc==LOCATION_EXTRA then Duel.SendtoDeck(rest,nil,SEQ_DECKSHUFFLE,REASON_RULE)
 elseif loc==LOCATION_REMOVED then Duel.Remove(rest,(pos&POS_FACEDOWN)~=0 and POS_FACEDOWN or POS_FACEUP,REASON_RULE)
 else Duel.SendtoGrave(rest,REASON_RULE) end
end
-- Use an adjustment event rather than recursive leave-field events; this also
-- catches failed/negated summons where the center never successfully arrived.
function M.adjust(e,tp)
 local pending={}
 for unit in pairs(M.units) do
  if unit.active then
   for _,tc in ipairs(unit.cards) do
    if not tc:IsLocation(LOCATION_MZONE) then
     pending[#pending+1]={unit,tc,false}
     break
    elseif tc:GetControler()~=unit.player or not tc:IsFaceup() then
     pending[#pending+1]={unit,tc,true}
     break
    end
   end
  end
 end
 for _,p in ipairs(pending) do
  if p[1].active then
   M.operation_cleanup(p[1],p[2])
   if p[3] and p[2]:IsLocation(LOCATION_MZONE) then Duel.SendtoGrave(p[2],REASON_RULE) end
  end
 end
end
function M.install(c,desc)
 Duel.AddCustomActivityCounter(M.core,ACTIVITY_SPSUMMON,function(tc) return not tc:IsSummonLocation(LOCATION_EXTRA) end)
 local e=Effect.CreateEffect(c)
 e:SetDescription(desc)
 e:SetType(EFFECT_TYPE_FIELD)
 e:SetCode(EFFECT_SPSUMMON_PROC)
 e:SetProperty(M.protected)
 e:SetRange(LOCATION_HAND)
 e:SetCondition(M.condition)
 e:SetOperation(M.operation)
 e:SetValue(SUMMON_TYPE_MAXIMUM)
 c:RegisterEffect(e)
 -- Register once per duel (per-copy duplication not needed).
 if not M.events then
  M.events=true
  local f=Effect.GlobalEffect()
  f:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
  f:SetCode(EVENT_ADJUST)
  f:SetOperation(M.adjust)
  Duel.RegisterEffect(f,0)
 end
end
