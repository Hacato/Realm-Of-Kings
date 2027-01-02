-- Shared counters for the KNSB party. One global tracker per duel.
if not ROK_KNSB then
 ROK_KNSB={}
 local k=ROK_KNSB
 k.SET=0x988
 k.ALL=99880901
 k.KNSB=99880902
 k.PURE=99880903
 k.SENT=99880904
 k.disabled={}
 function k.init(c)
  if k.loaded then return end
  k.loaded=true
  local e=Effect.GlobalEffect()
  e:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
  e:SetCode(EVENT_CHAIN_DISABLED)
  e:SetOperation(function(e,tp,eg,ep,ev) k.disabled[ev]=true end)
  Duel.RegisterEffect(e,0)
  local n=e:Clone()
  n:SetCode(EVENT_CHAIN_NEGATED)
  Duel.RegisterEffect(n,0)
  local a=Effect.GlobalEffect()
  a:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
  a:SetCode(EVENT_CHAIN_SOLVED)
  a:SetOperation(function(e,tp,eg,ep,ev,re,r,rp)
   if not k.disabled[ev] and re and re:IsHasType(EFFECT_TYPE_ACTIVATE) and re:IsSpellEffect() then
    Duel.RegisterFlagEffect(rp,k.ALL,RESET_PHASE+PHASE_END,0,1)
    local rc=re:GetHandler()
    if rc:IsSetCard(k.SET) then Duel.RegisterFlagEffect(rp,k.KNSB,RESET_PHASE+PHASE_END,0,1) end
    if rc:IsCode(99880080) then Duel.RegisterFlagEffect(rp,k.PURE,RESET_PHASE+PHASE_END,0,1) end
   end
   k.disabled[ev]=nil
  end)
  Duel.RegisterEffect(a,0)
  local z=a:Clone()
  z:SetCode(EVENT_CHAIN_END)
  z:SetOperation(function() k.disabled={} end)
  Duel.RegisterEffect(z,0)
  local g=a:Clone()
  g:SetCode(EVENT_TO_GRAVE)
  g:SetOperation(function(e,tp,eg)
   for p=0,1 do
    if eg:IsExists(function(tc) return tc:IsPreviousLocation(LOCATION_MZONE) and tc:IsPreviousControler(p) and tc:IsControler(p) and tc:IsMonster() end,1,nil) then Duel.RegisterFlagEffect(p,k.SENT,RESET_PHASE+PHASE_END,0,1) end
   end
  end)
  Duel.RegisterEffect(g,0)
 end
 function k.party(tc) return tc:IsFaceup() and tc:IsSetCard(k.SET) and tc:IsMonster() end
 function k.sp(tc,e,tp) return tc:IsSetCard(k.SET) and tc:IsMonster() and tc:IsCanBeSpecialSummoned(e,0,tp,false,false) end
 function k.search(tc) return tc:IsSetCard(k.SET) and tc:IsAbleToHand() end
 function k.spell(tc) return tc:IsSpell() and tc:IsAbleToHand() end
 function k.count(tp,exc) return Duel.GetMatchingGroup(k.party,tp,LOCATION_MZONE,0,exc):GetClassCount(Card.GetCode) end
 function k.burn(e,re,val,r,rp,rc) return (r&REASON_EFFECT)>0 and val>0 and re and re:GetHandler():IsSetCard(k.SET) end
 function k.changeatk(c,source,n,reset)
  local e=Effect.CreateEffect(source)
  e:SetType(EFFECT_TYPE_SINGLE)
  e:SetCode(EFFECT_UPDATE_ATTACK)
  e:SetValue(n)
  e:SetReset(RESET_EVENT+RESETS_STANDARD+(reset or 0))
  c:RegisterEffect(e)
 end
end
