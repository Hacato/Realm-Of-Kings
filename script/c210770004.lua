--Labyrinth Shadow
local s,id=GetID()
function s.initial_effect(c)
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_SINGLE)
 e1:SetCode(EFFECT_DEFENSE_ATTACK)
 e1:SetCondition(s.has_support)
 e1:SetValue(0) -- The battle calculation uses ATK, not DEF.
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
 -- Printed forced send ("your opponent must send") and original archive
 -- ignore immunity. Actual native grave-send restrictions still apply.
 e2:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
 e2:SetCode(EVENT_ADJUST)
 e2:SetRange(LOCATION_MZONE)
 e2:SetOperation(s.adjustop)
 c:RegisterEffect(e2)

 local e3=Effect.CreateEffect(c)
 e3:SetDescription(aux.Stringid(id,0))
 e3:SetType(EFFECT_TYPE_IGNITION)
 e3:SetRange(LOCATION_MZONE)
 e3:SetCountLimit(1,0,EFFECT_COUNT_CODE_SINGLE)
 e3:SetCondition(function(e) return not s.field(e) end)
 e3:SetTarget(s.seqtg)
 e3:SetOperation(s.seqop)
 c:RegisterEffect(e3)
 local e4=e3:Clone()
 e4:SetType(EFFECT_TYPE_QUICK_O)
 e4:SetCode(EVENT_FREE_CHAIN)
 e4:SetHintTiming(0,TIMINGS_CHECK_MONSTER_E)
 e4:SetCondition(s.field)
 c:RegisterEffect(e4)
end
s.listed_names={25955164,62340868,98434877,210770012}

function s.named(c)
 return c:IsFaceup() and (c:IsCode(25955164,62340868,98434877) or c:ListsCode(25955164,62340868,98434877))
end
function s.has_support(e)
 return Duel.IsExistingMatchingCard(s.named,e:GetHandlerPlayer(),LOCATION_ONFIELD,0,1,e:GetHandler())
end
function s.field(e)
 local tc=Duel.GetFieldCard(e:GetHandlerPlayer(),LOCATION_FZONE,0)
 return tc and tc:IsFaceup() and tc:IsCode(210770012)
end
function s.zones(c,tp)
 if not c:IsFaceup() or not c:IsLocation(LOCATION_MZONE) or not c:IsControler(tp) or c:GetSequence()>4 then return 0 end
 local mask=0
 for i=0,4 do
  if i~=c:GetSequence() then
   local tc=Duel.GetFieldCard(tp,LOCATION_MZONE,i)
   if tc or Duel.CheckLocation(tp,LOCATION_MZONE,i) then mask=mask|(1<<i) end
  end
 end
 return mask
end
function s.seqtg(e,tp,eg,ep,ev,re,r,rp,chk)
 local mask=s.zones(e:GetHandler(),tp)
 if chk==0 then return mask~=0 end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOZONE)
 local zone=Duel.SelectFieldZone(tp,1,LOCATION_MZONE,0,0xffffffff~mask)
 Duel.Hint(HINT_ZONE,tp,zone)
 e:SetLabel(math.floor(math.log(zone,2)))
end
function s.seqop(e,tp)
 local c=e:GetHandler()
 local seq=e:GetLabel()
 if not c:IsRelateToEffect(e) or s.zones(c,tp)&(1<<seq)==0 then return end
 local tc=Duel.GetFieldCard(tp,LOCATION_MZONE,seq)
 if tc then Duel.SwapSequence(c,tc) else Duel.MoveSequence(c,seq) end
end

function s.adjustop(e,tp)
 local c=e:GetHandler()
 if not c:IsFaceup() then return end
 local def=c:GetDefense()
 local g=c:GetColumnGroup():Filter(function(tc)
  return tc:IsControler(1-tp) and tc:IsLocation(LOCATION_MZONE) and tc:IsFaceup()
   and tc:GetAttack()<def and tc:IsAbleToGrave()
 end,nil)
 if #g>0 then Duel.SendtoGrave(g,REASON_EFFECT) end
end
