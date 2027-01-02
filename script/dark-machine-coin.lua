-- Scoped source restoration: native coin tosses with Heavy Metal Raiders' named
-- replacement. No changes to global Duel/Card APIs or stock scripts.
DarkMachine=DarkMachine or {}
function DarkMachine.HasRaiders(tp)
 return Duel.IsExistingMatchingCard(aux.FaceupFilter(Card.IsCode,3113667),tp,LOCATION_FZONE,0,1,nil)
end
function DarkMachine.Heads(...)
 local ct=0
 for _,v in ipairs({...}) do if v==COIN_HEADS then ct=ct+1 end end
 return ct
end
function DarkMachine.Coin(e,tp,n,raiders,mandatory)
 local ce=nil
 if raiders and DarkMachine.HasRaiders(tp) then
  -- Register only for this exact resolving source's single native toss.
  -- The engine then emits EVENT_TOSS_COIN with the final changed results,
  -- so Proton Blast and Slot Machine see real heads, not invented totals.
  ce=Effect.CreateEffect(e:GetHandler())
  ce:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
  ce:SetCode(EVENT_TOSS_COIN_NEGATE)
  ce:SetLabelObject(e)
  ce:SetCondition(function(ce,p,eg,ep,ev,re,r,rp)
   return re==ce:GetLabelObject() and ep==tp and ev==n and DarkMachine.HasRaiders(tp)
  end)
  ce:SetOperation(function(ce,p,eg,ep,ev)
   local cur={Duel.GetCoinResult()}
   local ct=0
   for i=1,ev do if cur[i]==COIN_HEADS then ct=ct+1 end end
   if ct==ev then return end
   if mandatory or Duel.SelectYesNo(tp,aux.Stringid(49511705,0)) then
    local heads={}
    for i=1,ev do heads[i]=COIN_HEADS end
    Duel.SetCoinResult(table.unpack(heads))
   end
  end)
  ce:SetReset(RESET_CHAIN)
  Duel.RegisterEffect(ce,tp)
 end
 local result={Duel.TossCoin(tp,n)}
 if ce then ce:Reset() end
 return table.unpack(result)
end
