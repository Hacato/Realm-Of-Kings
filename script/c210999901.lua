--Protector Priest Isis
local s,id=GetID()
s.listed_names={CARD_EXCHANGE_SPIRIT}
function s.initial_effect(c)
 Xyz.AddProcedure(c,nil,4,2)
 c:EnableReviveLimit()
 local e=Effect.CreateEffect(c)
 e:SetDescription(aux.Stringid(id,0))
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetRange(LOCATION_MZONE)
 e:SetCountLimit(1,id)
 e:SetCost(s.cost)
 e:SetOperation(s.protect)
 c:RegisterEffect(e)
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,1))
 e2:SetCategory(CATEGORY_ATKCHANGE|CATEGORY_TOHAND|CATEGORY_DECKDES)
 e2:SetType(EFFECT_TYPE_IGNITION)
 e2:SetRange(LOCATION_MZONE)
 e2:SetCountLimit(1,{id,1})
 e2:SetCost(s.atkcost)
 e2:SetTarget(s.atktg)
 e2:SetOperation(s.atkop)
 c:RegisterEffect(e2,false,REGISTER_FLAG_DETACH_XMAT)
end
function s.tgfilter(c)
 return (c:IsCode(CARD_EXCHANGE_SPIRIT) or c:ListsCode(CARD_EXCHANGE_SPIRIT)) and c:IsAbleToGraveAsCost()
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.tgfilter,tp,LOCATION_DECK,0,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
 local g=Duel.SelectMatchingCard(tp,s.tgfilter,tp,LOCATION_DECK,0,1,1,nil)
 Duel.SendtoGrave(g,REASON_COST)
end
function s.etarget(e,c) return c:IsAttribute(ATTRIBUTE_EARTH) and c:IsRace(RACE_FAIRY) end
function s.protect(e,tp)
 local x=Effect.CreateEffect(e:GetHandler())
 x:SetType(EFFECT_TYPE_FIELD) x:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
 x:SetTargetRange(LOCATION_MZONE,0) x:SetTarget(s.etarget) x:SetValue(1)
 x:SetReset(RESET_PHASE|PHASE_END,2)
 Duel.RegisterEffect(x,tp)
 local y=x:Clone()
 y:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
 Duel.RegisterEffect(y,tp)
end
function s.atkcost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return e:GetHandler():CheckRemoveOverlayCard(tp,1,REASON_COST) end
 e:GetHandler():RemoveOverlayCard(tp,1,1,REASON_COST)
end
function s.atktg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)>=5 end
 local codes={}
 for i=1,5 do
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CODE)
  codes[i]=Duel.AnnounceCard(tp)
 end
 e:SetOperation(function(e,tp) s.atkop(e,tp,table.unpack(codes)) end)
 Duel.SetPossibleOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
 Duel.SetPossibleOperationInfo(0,CATEGORY_DECKDES,nil,0,tp,4)
end
function s.atkop(e,tp,...)
 if Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)<5 then return end
 local c=e:GetHandler()
 Duel.ConfirmDecktop(tp,5)
 local g=Duel.GetDecktopGroup(tp,5)
 local codes={...}
 local n=g:FilterCount(function(tc) return tc:IsCode(table.unpack(codes)) end,nil)
 if c:IsRelateToEffect(e) and c:IsFaceup() and n>0 then
  local x=Effect.CreateEffect(c)
  x:SetType(EFFECT_TYPE_SINGLE) x:SetCode(EFFECT_UPDATE_ATTACK)
  x:SetValue(n*500)
  x:SetReset(RESET_EVENT|RESETS_STANDARD_DISABLE)
  c:RegisterEffect(x)
 end
 local hg=g:Filter(Card.IsAbleToHand,nil)
 if n==5 and #hg>0 and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then
  Duel.DisableShuffleCheck()
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
  local sg=hg:Select(tp,1,1,nil)
  if #sg>0 and Duel.SendtoHand(sg,nil,REASON_EFFECT)>0 and sg:GetFirst():IsLocation(LOCATION_HAND) then
   Duel.ConfirmCards(1-tp,sg)
   Duel.ShuffleHand(tp)
   g:Sub(sg)
   local rest=g:Filter(Card.IsLocation,nil,LOCATION_DECK)
   if #rest>0 then Duel.SendtoGrave(rest,REASON_EFFECT|REASON_EXCAVATE) end
   return
  end
 end
 g:Match(Card.IsLocation,nil,LOCATION_DECK)
 if #g>0 then
  Duel.MoveToDeckBottom(g,tp)
  if #g>1 then Duel.SortDeckbottom(tp,tp,#g) end
 end
end
